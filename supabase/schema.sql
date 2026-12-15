-- Lá rách đùm lá rách — full database schema.
-- Paste the whole file into Supabase Dashboard → SQL Editor → Run, on a NEW, EMPTY project.
-- It is the three migrations applied to the live project, in order.

-- ===== 1. init_schema =====
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 40),
  avatar text not null default '' check (char_length(avatar) <= 80),
  team text not null default '' check (char_length(team) <= 40),
  location text not null default '' check (char_length(location) <= 60),
  contacts jsonb not null default '[]'::jsonb
    check (jsonb_typeof(contacts) = 'array' and jsonb_array_length(contacts) <= 12 and pg_column_size(contacts) < 4000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.items (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  cat text not null default 'other',
  mode text not null default 'lend',
  mode_text text not null default '' check (char_length(mode_text) <= 40),
  cond text not null default 'forever',
  cond_text text not null default '' check (char_length(cond_text) <= 50),
  note text not null default '' check (char_length(note) <= 200),
  photo text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index items_owner_idx on public.items(owner);

create table public.regs (
  id uuid primary key default gen_random_uuid(),
  from_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  to_id uuid not null references public.profiles(id) on delete cascade,
  msg text not null check (char_length(msg) between 1 and 500),
  vis text not null default 'public' check (vis in ('public','private')),
  item_id uuid references public.items(id) on delete set null,
  item_name text not null default '',
  gift text not null default '' check (char_length(gift) <= 80),
  due date,
  gift_done boolean not null default false,
  done_at timestamptz,
  done_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (from_id <> to_id)
);
create index regs_from_idx on public.regs(from_id);
create index regs_to_idx on public.regs(to_id);
create index regs_item_idx on public.regs(item_id);
create index regs_done_by_idx on public.regs(done_by);

-- auto profile on sign up
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, left(coalesce(nullif(new.raw_user_meta_data->>'display_name',''), split_part(new.email,'@',1)), 40));
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at = now(); return new; end $$;
create trigger profiles_touch before update on public.profiles for each row execute function public.touch_updated_at();
create trigger items_touch before update on public.items for each row execute function public.touch_updated_at();

-- RLS
alter table public.profiles enable row level security;
alter table public.items enable row level security;
alter table public.regs enable row level security;

create policy "profiles readable by members" on public.profiles for select to authenticated using (true);
create policy "update own profile" on public.profiles for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

create policy "items readable by members" on public.items for select to authenticated using (true);
create policy "insert own items" on public.items for insert to authenticated with check ((select auth.uid()) = owner);
create policy "update own items" on public.items for update to authenticated using ((select auth.uid()) = owner) with check ((select auth.uid()) = owner);
create policy "delete own items" on public.items for delete to authenticated using ((select auth.uid()) = owner);

create policy "see public or own regs" on public.regs for select to authenticated
  using (vis = 'public' or (select auth.uid()) = from_id or (select auth.uid()) = to_id);
create policy "send regs as self" on public.regs for insert to authenticated
  with check ((select auth.uid()) = from_id);
create policy "participants update gift" on public.regs for update to authenticated
  using ((select auth.uid()) in (from_id, to_id)) with check ((select auth.uid()) in (from_id, to_id));
create policy "sender deletes reg" on public.regs for delete to authenticated using ((select auth.uid()) = from_id);

-- participants may only change gift status columns
revoke update on public.regs from authenticated, anon;
grant update (gift_done, done_at, done_by) on public.regs to authenticated;
-- nobody anonymous touches tables
revoke all on public.profiles, public.items, public.regs from anon;

-- live updates
alter publication supabase_realtime add table public.items, public.regs, public.profiles;

-- photo storage: public read, members write into their own folder
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos','photos', true, 5242880, array['image/jpeg','image/png','image/webp','image/gif']);
create policy "members upload own photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "members delete own photos" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- ===== 2. revoke_trigger_fn_exec =====
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.touch_updated_at() from public, anon, authenticated;

-- ===== 3. messages (contacts column is already in profiles above) =====
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  from_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  to_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  item_id uuid references public.items(id) on delete set null,
  item_name text not null default '' check (char_length(item_name) <= 80),
  read_at timestamptz,
  created_at timestamptz not null default now(),
  check (from_id <> to_id)
);
create index messages_from_idx on public.messages(from_id, created_at);
create index messages_to_idx on public.messages(to_id, created_at);
create index messages_item_idx on public.messages(item_id);
alter table public.messages enable row level security;
revoke all on public.messages from anon;
create policy "participants read messages" on public.messages for select to authenticated
  using ((select auth.uid()) in (from_id, to_id));
create policy "send messages as self" on public.messages for insert to authenticated
  with check ((select auth.uid()) = from_id);
create policy "recipient marks read" on public.messages for update to authenticated
  using ((select auth.uid()) = to_id) with check ((select auth.uid()) = to_id);
revoke update on public.messages from authenticated;
grant update (read_at) on public.messages to authenticated;
alter publication supabase_realtime add table public.messages;
