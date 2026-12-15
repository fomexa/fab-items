# Hướng dẫn: cuumang.fabers.workers.dev

App **Lá rách đùm lá rách** chạy trên 3 dịch vụ miễn phí. Bạn không cần server riêng.

| Phần | Dịch vụ | Vai trò | Bạn vào đâu |
|---|---|---|---|
| Code | GitHub `fomexa/fab-items` | Lưu code, sửa code là app tự cập nhật | github.com/fomexa/fab-items |
| Trang web | Cloudflare Worker `cuumang` | Phát trang tại https://cuumang.fabers.workers.dev | dash.cloudflare.com → Workers & Pages → cuumang |
| Dữ liệu + đăng nhập | Supabase `la-rach-dum-la-rach` | Tài khoản, món đồ, Reg, tin nhắn, ảnh | supabase.com/dashboard |

## 1. Cài skill cho Claude (làm 1 lần)

1. Tải file `build-app-claudecode-github-cloudflare.zip` (Claude gửi kèm trong chat), **không giải nén**.
2. Vào claude.ai → **Settings** → **Capabilities** (hoặc **Customize**) → mục **Skills** → **Upload skill** → chọn file zip → bật skill lên.
3. Skill dùng được ở claude.ai và trong extension **Claude in Chrome** (cùng tài khoản).

## 2. Dùng skill với Claude in Chrome

1. Đăng nhập sẵn GitHub, Cloudflare, Supabase trên Chrome. Claude sẽ không gõ mật khẩu thay bạn.
2. Mở extension Claude in Chrome, gõ một trong các câu:
   - "Build cloudflare app lá rách bị lỗi, sửa giúp" → chế độ **sửa / deploy lại**
   - "Đổi link app lá rách thành `xyz.fabers.workers.dev`" → chế độ **đổi URL**
   - "Dựng một bản app lá rách mới cho team khác" → chế độ **bản mới** (Supabase mới + Worker mới)
3. Claude sẽ hỏi lại trước khi bấm những nút cấp quyền, tạo project hoặc xoá. Bạn trả lời "ok" thì nó làm tiếp.
4. Cuối cùng Claude báo: link app, đã đổi gì, checklist ✅/❌, việc bạn cần làm tiếp.

## 3. Vận hành hằng ngày

**Cập nhật app:** sửa code trên nhánh `claude/bold-ptolemy-n750qz` (tự sửa hoặc nhờ Claude Code). Cloudflare tự deploy lại sau khoảng 1 phút. Xem trạng thái ở Worker `cuumang` → **Deployments**.

**Thêm người dùng:** gửi link, mọi người tự đăng ký bằng email + mật khẩu, vào được ngay.

**Ai đó quên mật khẩu:** họ bấm "Quên mật khẩu?" ở màn đăng nhập. Email của Supabase gửi được vài thư mỗi giờ. Nếu không nhận được, đợi rồi thử lại.

**Xoá tài khoản hoặc nội dung xấu:** Supabase → **Authentication → Users** → chọn người → **Delete user**. Món đồ, Reg, tin nhắn của người đó tự xoá theo.

**App báo "Lỗi tải dữ liệu":** thường do gói Free của Supabase tạm dừng project khi cả tuần không ai dùng. Vào Supabase → project → **Restore project**, đợi vài phút. Dữ liệu vẫn còn.

## 4. Những chỗ cài đặt quan trọng (đừng đổi nếu không cần)

| Ở đâu | Cài đặt | Giá trị |
|---|---|---|
| Cloudflare → cuumang → Settings | Build command / Deploy command | trống / `npx wrangler deploy` |
| Repo → `wrangler.jsonc` | `name` | `cuumang`, phải trùng tên Worker |
| Cloudflare → Account details | Subdomain | `fabers` |
| Supabase → Authentication → Email | Confirm email | Tắt |
| Supabase → Authentication → URL Configuration | Site URL, Redirect URLs | `https://cuumang.fabers.workers.dev` |

Đổi link app luôn cần đổi 3 chỗ: tên Worker, `wrangler.jsonc`, Site URL. Skill làm đủ cả 3.

## 5. Giới hạn gói miễn phí

- Cloudflare: 100.000 lượt truy cập/ngày, quá đủ.
- Supabase Free: 500 MB database, 1 GB ảnh, tạm dừng nếu 1 tuần không ai dùng.
- Thông báo trình duyệt chỉ hiện khi tab app còn mở. Muốn nhận cả khi đã đóng tab thì cần làm thêm Web Push.
