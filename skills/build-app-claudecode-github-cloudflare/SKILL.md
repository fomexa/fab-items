---
name: build-app-claudecode-github-cloudflare
description: Set up, redeploy or repair the "Lá rách đùm lá rách" item-sharing web app (static site in GitHub + Cloudflare Workers static assets + Supabase auth/database) by driving the GitHub, Cloudflare and Supabase dashboards in the browser. Use when the user asks to deploy, launch, re-deploy, move, clone for another team, rename the URL, fix a failed Cloudflare build, or set up sign-up/email settings for this app or a copy of it (repo fomexa/fab-items, live at cuumang.fabers.workers.dev). Trigger on "deploy app lá rách", "setup cloudflare cho app", "dựng lại app", "đổi link app", "build cloudflare bị lỗi", "setup supabase cho app", "launch cuumang".
---

# Deploy "Lá rách đùm lá rách" (GitHub → Cloudflare Workers → Supabase)

You drive three web dashboards in the user's browser. The app has **no build step**: Cloudflare serves the `site/` folder as static files; Supabase provides sign-up, database, realtime and photo storage.

```
GitHub repo (site/ + wrangler.jsonc) ──push──▶ Cloudflare Workers Builds ──▶ https://<worker>.<subdomain>.workers.dev
                                                                                   │
                               Supabase (Auth + Postgres RLS + Realtime + Storage) ◀┘  (keys are in site/index.html)
```

Current live setup and every ID you need: `references/current-deployment.md`. Read it first.

## Ground rules (non-negotiable)

1. **The user signs in, not you.** If a page asks for a password, 2FA code, or OAuth consent, stop and ask the user to do it, then continue.
2. **Ask before any step that grants access, costs money, or deletes**: "Install & Authorize" on GitHub, creating a Supabase project, upgrading a plan, deleting/renaming a Worker or project. Show what you will click and wait for "ok".
3. **Never type or paste secrets** (database password, `service_role`/secret keys, API tokens) anywhere. The only key that belongs in code is the Supabase **publishable** key (`sb_publishable_…`), which is public by design.
4. **Look before you click.** Take a screenshot at each step; dashboards change. If a label in this skill is missing, find the closest equivalent and tell the user what differed.
5. **One change at a time, then verify** (build log green, URL loads, setting shows saved).

## Step 0 — Decide the mode

Ask the user which one (one question):

| Mode | When | Do steps |
|---|---|---|
| **A. Redeploy / fix** | App already live; build failed, or code changed | 3 → 5 (skip 1, 2) |
| **B. Change URL** | New worker name or subdomain | "Change the URL" section, then 4 → 5 |
| **C. Fresh copy** | New team/company wants their own instance | 1 → 5 in order |

Inputs to collect for mode C: GitHub repo + branch, desired worker name (becomes the first part of the URL), Cloudflare account subdomain (second part), Supabase region (default Singapore for Vietnam).

## Step 1 — Supabase project (mode C only)

1. supabase.com/dashboard → **New project**. Name it like the app, region **Southeast Asia (Singapore)**, Free plan. The user types/generates the database password themselves (rule 3). **Ask first** (rule 2).
2. Wait until the project status is healthy (1–2 min).
3. **SQL Editor** → New query → paste the full contents of `supabase/schema.sql` from the repo (open it on github.com, "Raw", copy) → **Run**. Expect "Success. No rows returned". If it fails, stop and show the error; do not run it twice (it is not idempotent).
4. **Project Settings → API Keys**: copy the **Project URL** (`https://<ref>.supabase.co`) and the **Publishable key** (`sb_publishable_…`). Never the secret key.
5. On github.com open `site/index.html` → pencil (Edit) → find the line `const SB_URL='…',SB_KEY='…';` (around line 177) → replace both values → **Commit changes** directly to the deploy branch with message "Point app to new Supabase project".

## Step 2 — Let Cloudflare read the GitHub repo (first time per GitHub account)

Usually triggered from Cloudflare ("Continue with GitHub"). On the GitHub screen "Install & Authorize on your personal account":
- Choose **Only select repositories** → pick only the app repo.
- Permissions listed (read metadata; read/write code, deployments, checks, PRs) are Cloudflare's standard set. Fine.
- **Ask the user**, then click **Install & Authorize** (rule 2).

To add the repo later: github.com → Settings → Applications → Installed GitHub Apps → Cloudflare Workers and Pages → Configure → Repository access.

## Step 3 — Cloudflare Worker from the repo

1. dash.cloudflare.com → **Workers & Pages** → **Create application** → **From Git repository** → **Continue with GitHub** → pick the repo.
   - This creates a **Worker** (URL `*.workers.dev`), not a Pages project. That is intended: `wrangler.jsonc` at the repo root tells it to serve `./site`.
2. Settings on the setup page:

   | Field | Value |
   |---|---|
   | Project / Worker name | **exactly** the `"name"` in `wrangler.jsonc` (now `cuumang`) |
   | Build command | *(empty)* |
   | Deploy command | `npx wrangler deploy` |
   | Root directory / path | `/` |
   | Build variables | none |

3. Click **Deploy**. Open **Deployments** and watch: Initializing → Cloning → Installing → Deploying, all green (≈1 min).
4. Production branch = the repo's default branch. If the user needs another branch: Worker → **Settings → Build → Branch control**.
5. Every later push to that branch redeploys automatically. Nothing else to do for code updates.

## Step 4 — Supabase auth settings

In the Supabase project:
1. **Authentication → Sign In / Providers → Email**: **Confirm email = OFF** (sign-up is instant; Supabase's built-in mailer only sends a few emails per hour). Save.
2. **Authentication → URL Configuration**:
   - **Site URL** = the live URL, e.g. `https://cuumang.fabers.workers.dev`
   - **Redirect URLs** → add the same URL (password-reset links land here). Save.

## Step 5 — Verify (always)

Checklist; report each as ✅/❌ with evidence:
- [ ] Latest Cloudflare deployment is green and its commit matches the newest commit on the branch.
- [ ] Opening the URL shows the sign-up screen "Tạo tài khoản" (not a Cloudflare error, not a blank page).
- [ ] The user (not you) signs up with a test account and lands on "Của chùa". Ask them to try; do not invent credentials.
- [ ] Auth settings in Step 4 show saved values.
- [ ] Supabase **Advisors → Security** shows no errors (warnings: report them, don't change anything without asking).

## Change the URL

URL = `https://<worker-name>.<account-subdomain>.workers.dev`. `name.workers.dev` with a single part is impossible.

- **Account subdomain** (second part, shared by all Workers in the account): Workers & Pages → right panel **Account details → Subdomain** → pencil → new value. Takes a few minutes to go live.
- **Worker name** (first part) must match in two places, or the next build fails:
  1. Edit `wrangler.jsonc` on github.com → `"name": "<new>"` → commit.
  2. Worker → **Settings → General → Name** → same value → save.
  3. Deployments → **Retry build** if the build that the commit triggered failed.
- Then redo **Step 4** (Site URL + Redirect URLs) with the new address.

## Troubleshooting

See `references/troubleshooting.md` for symptoms → cause → fix. The top three:
- **Build fails with a name mismatch** → Worker name ≠ `wrangler.jsonc` name. Make them equal, Retry build.
- **No "Production branch" field / only "Deploy command"** → you are in the Workers flow; that is correct for this app (branch = repo default).
- **Sign-up says to check email** → Confirm email is still ON (Step 4.1).

## Report back

End with: live URL, what you changed (each setting + new value), checklist results, anything you could not do and why, and the next action for the user.
