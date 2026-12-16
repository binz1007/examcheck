# Bật lớp học trực tuyến

Làm một lần, khoảng 10 phút.

1. **Tạo máy chủ.** Vào [supabase.com](https://supabase.com), tạo tài khoản và một project mới (gói miễn phí). Chọn vùng Singapore cho gần Việt Nam.
2. **Tạo bảng dữ liệu.** Mở **SQL Editor**, dán toàn bộ nội dung tệp `schema.sql`, bấm **Run**.
3. **Đăng ký tài khoản.** Mở **Authentication > Sign In / Providers > Email**. Để học sinh đăng ký xong vào được ngay thì tắt **Confirm email**. Đổi lại, trang không kiểm tra được email có đúng của người đăng ký hay không. Muốn giữ xác nhận email thì phải cài thêm SMTP riêng, vì email có sẵn của Supabase gửi rất hạn chế.
4. **Nối với web.** Trong repo GitHub, mở **Settings > Secrets and variables > Actions > Variables** rồi thêm hai biến:
   - `SUPABASE_URL`: địa chỉ project, dạng `https://xxxx.supabase.co`
   - `SUPABASE_PUBLISHABLE_KEY`: khoá **publishable** trong **Project Settings > API Keys**
5. Chạy lại workflow để build và đưa web lên.

Không dùng khoá **secret** hoặc **service_role**: ai mở web cũng đọc được khoá nằm trong đó, và hai khoá này bỏ qua mọi quy tắc phân quyền.

## Đặt lại mật khẩu cho học sinh

Trang chưa có tự đặt lại mật khẩu. Người quản lý mở **Authentication > Users** trong Supabase để xử lý.

## Kiểm tra quyền truy cập

`tests/security_test.sql` chạy tự động trong GitHub Actions trên Postgres thật, mỗi lần code thay đổi.
