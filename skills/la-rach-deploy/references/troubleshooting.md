# Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Build log: name in wrangler config doesn't match / Worker name mismatch | Worker renamed in one place only | Make Worker Settings → General → Name equal `"name"` in `wrangler.jsonc`; Retry build |
| Build log: "Missing entry-point" or "no assets directory" | `wrangler.jsonc` missing or `assets.directory` wrong | File must be at repo root with `"assets": {"directory": "./site"}` |
| Setup page has no "Production branch" | Workers flow (not Pages) | Expected. Branch = repo default; change later in Settings → Build → Branch control |
| Can't find the repo in Cloudflare's list | GitHub app installed for other repos only | GitHub → Settings → Applications → Cloudflare Workers and Pages → Configure → add repo |
| URL shows a Cloudflare error or "not found" right after a subdomain change | DNS for the new subdomain still propagating | Wait 5–10 min, reload |
| Page loads but says "Không tải được thư viện kết nối" | `site/vendor/supabase-2.119.2.js` missing or blocked | Check the file exists in the repo and in the deployment's assets |
| "Lỗi tải dữ liệu" after sign-in | Supabase project paused, or wrong SB_URL/SB_KEY | Restore project in Supabase; compare keys with Project Settings → API Keys |
| Sign-up shows "Mở email xác nhận" | Confirm email ON | Authentication → Sign In / Providers → Email → Confirm email OFF |
| Password-reset email link opens localhost or old URL | Site URL / Redirect URLs outdated | Authentication → URL Configuration → update both |
| "Email rate limit exceeded" | Supabase built-in mailer limit | Wait an hour, or set up custom SMTP (Authentication → Emails → SMTP) |
| Browser notifications never show | User blocked them, or tab closed | Lock icon next to address bar → Notifications → Allow; popups need the tab open |
| Old version still shown after a green build | Browser cache | Hard reload (Ctrl+Shift+R) |
