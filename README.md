# Lá rách đùm lá rách

Kệ đồ chung, Reg (ghi nhận) và nhắn tin cho cộng đồng.

| Thư mục | Là gì |
|---|---|
| `site/` | Bản public: trang tĩnh deploy lên **Cloudflare Pages**, đăng nhập và dữ liệu qua **Supabase** |
| `artifact/` | Bản đầu tiên chạy trên claude.ai (artifact), giữ lại để tham khảo |

## Deploy lên Cloudflare Pages

1. Cloudflare dashboard → **Workers & Pages** → **Create** → **Pages** → **Connect to Git**.
2. Chọn repo `fomexa/fab-items`, chọn branch muốn chạy production.
3. Build settings: **Framework preset** = None, **Build command** = để trống, **Build output directory** = `site`.
4. **Save and Deploy**. Mỗi lần push lên branch đó, Cloudflare tự deploy lại.

## Supabase

- Project: `la-rach-dum-la-rach` (ap-southeast-1). URL và publishable key nằm trong `site/index.html`. Key này được thiết kế để dùng ở trình duyệt; quyền truy cập do Row Level Security quyết định.
- Bảng: `profiles` (tự tạo khi đăng ký, có `contacts` dạng danh sách), `items`, `regs`, `messages`. Ảnh nằm trong bucket `photos`, mỗi người chỉ ghi vào thư mục của mình.
- Quyền chính: mọi thành viên đã đăng nhập đọc được hồ sơ và kệ đồ. Reg riêng tư và tin nhắn chỉ hai người trong cuộc đọc được. Khách chưa đăng nhập không đọc được gì.

Cấu hình cần làm trong Supabase dashboard (Authentication):
- **Sign In / Providers → Email → Confirm email**: tắt nếu muốn đăng ký xong dùng ngay.
- **URL Configuration → Site URL**: điền link Cloudflare Pages (để link "Quên mật khẩu" trỏ đúng chỗ).

## Thư viện

`site/vendor/supabase-2.119.2.js` là bản UMD của `@supabase/supabase-js` 2.119.2 (MIT, xem `site/vendor/supabase-LICENSE.txt`).
