# Website cộng đồng THPT Lê Duẩn

Website tĩnh triển khai trên GitHub Pages, dùng Supabase cho đăng nhập, bài viết, bình luận, hình ảnh và phân quyền quản trị.

## 1. Chuẩn bị
1. Tạo tài khoản/dự án tại https://supabase.com.
2. Mở **SQL Editor**, chạy toàn bộ `schema.sql`.
3. Vào **Project Settings → API**, sao chép Project URL và anon/publishable key.
4. Điền hai giá trị vào `config.js`. Không bao giờ đưa `service_role` key vào website.
5. Đăng ký tài khoản đầu tiên trên website. Xác nhận email nếu Supabase yêu cầu.
6. Trong Supabase SQL Editor, cấp quyền admin cho tài khoản đó bằng lệnh (thay email):
   ```sql
   update public.profiles set role='admin' where email='email-cua-ban@example.com';
   ```
7. Đăng nhập trên trang chủ, mở `admin.html` để quản trị.

## 2. Đưa lên GitHub Pages
1. Tạo repository mới, ví dụ `thpt-le-duan`.
2. Tải toàn bộ file trong thư mục này lên repository (giữ nguyên cấu trúc).
3. Vào **Settings → Pages**.
4. Chọn **Deploy from a branch**, branch `main`, folder `/ (root)`, nhấn Save.
5. Đợi GitHub xuất bản website và mở địa chỉ GitHub Pages hiển thị tại trang Settings → Pages.

## 3. Ảnh thật của trường
Tạo thư mục `assets` và thêm ảnh được phép sử dụng, đặt tên `truong-thpt-le-duan.jpg`. Ảnh này dùng cho banner và phần giới thiệu. Thay các ô thư viện bằng ảnh thật của trường, thầy cô, học sinh và hoạt động ngoại khóa. Chỉ đăng ảnh có sự đồng ý/được phép sử dụng, đặc biệt với ảnh học sinh.

## 4. Lưu ý vận hành
- Đây là bản khởi tạo. Thông tin lịch sử, thành tích, giáo viên và cơ sở vật chất hiện là nội dung giới thiệu khái quát; cần được nhà trường xác nhận trước khi công bố như thông tin chính thức.
- Tài khoản thành viên cần đăng nhập mới đăng bài và bình luận. Khách có thể xem bài viết.
- Admin được cấp quyền bằng SQL; không có nút tự nâng quyền trong giao diện.
- Bật xác nhận email và cấu hình URL redirect trong Supabase Auth phù hợp với URL GitHub Pages.
- Chính sách RLS trong `schema.sql` là lớp bảo vệ dữ liệu. Kiểm thử kỹ trước khi dùng thật.
- Xóa bài sẽ tự xóa bình luận và metadata ảnh nhờ khóa ngoại; file ảnh trong Storage cần được dọn riêng nếu muốn tiết kiệm dung lượng.
