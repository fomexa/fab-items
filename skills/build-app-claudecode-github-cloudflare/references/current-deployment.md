# Current deployment (as of 2026-12-15)

| What | Value |
|---|---|
| Live URL | https://cuumang.fabers.workers.dev |
| GitHub repo | `fomexa/fab-items` (private) |
| Deploy branch | `claude/bold-ptolemy-n750qz` (the repo's default and only branch) |
| App files | `site/index.html` (whole app), `site/vendor/supabase-2.119.2.js`, `site/_headers` |
| Cloudflare config | `wrangler.jsonc` at repo root: `"name": "cuumang"`, `assets.directory: "./site"` |
| Cloudflare Worker | `cuumang`, built by Workers Builds; build command empty, deploy `npx wrangler deploy`, root `/` |
| Cloudflare account subdomain | `fabers` |
| Supabase project | `la-rach-dum-la-rach`, ref `ytlryzozqndjocjhzlzl`, region Singapore, Free plan |
| Supabase URL | `https://ytlryzozqndjocjhzlzl.supabase.co` |
| Publishable key | in `site/index.html` (`SB_KEY`), public by design |
| Auth | Email + password; Confirm email OFF; Site URL = live URL |
| Database schema | `supabase/schema.sql` (tables profiles, items, regs, messages; RLS on all; storage bucket `photos`) |

## Free-tier limits worth knowing
- Supabase Free pauses a project after ~1 week with no activity. Restore it from the dashboard (takes a few minutes); data is kept.
- Cloudflare Workers Free: 100,000 requests/day. Far above what this app needs.
- Supabase built-in email: a few emails per hour (only matters for password resets while Confirm email is OFF).
