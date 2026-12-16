# T.R.E.E – Góc sách Toán–Tin

**T.R.E.E** (Transfer – Retain – Evolve – Education) là ứng dụng web hỗ trợ cộng đồng sinh viên chia sẻ, tìm kiếm, nhận và tiếp tục chia sẻ sách đã qua sử dụng.

> **Trạng thái hiện tại:** ứng dụng web là frontend JavaScript chạy trên trình duyệt và lưu dữ liệu bằng `localStorage`. Các script SQL Server trong dự án là phần cơ sở dữ liệu độc lập; website hiện **chưa kết nối** tới SQL Server.

## Mục lục

- [Tính năng](#tính-năng)
- [Công nghệ và kiến trúc](#công-nghệ-và-kiến-trúc)
- [Cấu trúc dự án](#cấu-trúc-dự-án)
- [Chạy ứng dụng](#chạy-ứng-dụng)
- [Tài khoản demo](#tài-khoản-demo)
- [Dữ liệu và giới hạn hiện tại](#dữ-liệu-và-giới-hạn-hiện-tại)
- [SQL Server](#sql-server)
- [Nhóm thực hiện](#nhóm-thực-hiện)

## Tính năng

Ứng dụng có ba vai trò chính: **Sinh viên**, **Tình nguyện viên** và **Quản trị viên**.

| Phân hệ | Chức năng chính |
|---|---|
| Tài khoản | Đăng ký, đăng nhập, đăng xuất, cập nhật hồ sơ, đổi mật khẩu và luồng đặt lại mật khẩu demo |
| Kho sách | Duyệt, tìm kiếm, lọc và xem chi tiết sách |
| Chia sẻ sách | Đăng sách, xem và quản lý sách đã đăng; bài đăng có thể được quản trị viên duyệt |
| Yêu cầu nhận sách | Gửi và hủy yêu cầu; người chia sẻ xác nhận hoặc từ chối; theo dõi trạng thái và lịch sử yêu cầu |
| Bàn giao | Sắp xếp và ghi nhận bàn giao; tình nguyện viên có thể hỗ trợ; ghi nhận sự cố nếu có |
| Chia sẻ lại | Đăng ký chia sẻ lại sách đã nhận và xem lịch sử chia sẻ |
| Thông báo | Xem thông báo, đánh dấu đã đọc hoặc đánh dấu tất cả đã đọc |
| Quản trị | Quản lý tài khoản và danh mục; duyệt sách; quản lý quyền; xem thống kê; duyệt đơn tình nguyện viên; xử lý báo cáo và xem nhật ký |

Một yêu cầu nhận sách có thể đi qua các trạng thái như **Chờ xác nhận**, **Đã xác nhận**, **Đang sắp xếp bàn giao**, **Đã bàn giao**, **Bị từ chối**, **Đã hủy** hoặc **Có sự cố**.

## Công nghệ và kiến trúc

- **Giao diện:** HTML5, CSS3 và JavaScript thuần (ES6+), không dùng framework.
- **Web server:** Node.js, phục vụ các tệp tĩnh và hỗ trợ đường dẫn ứng dụng.
- **Lưu trữ hiện tại:** `localStorage` của trình duyệt.
- **Cơ sở dữ liệu thiết kế riêng:** Microsoft SQL Server, gồm script tạo cấu trúc và dữ liệu mẫu; chưa được nối vào ứng dụng web.
- **Đóng gói:** Dockerfile dùng Node.js 20 Alpine.

Luồng xử lý khái quát: trình duyệt tải giao diện → router chọn trang và kiểm tra trạng thái đăng nhập/vai trò → mã nghiệp vụ xử lý thao tác → dữ liệu được đọc hoặc ghi vào `localStorage`.

## Cấu trúc dự án

```text
TREE-ChiTiet/
├── index.html
├── server.js
├── package.json
├── Dockerfile
├── README.md
├── css/
│   ├── style.css
│   └── fly-landing.css
├── js/
│   ├── app.js
│   ├── auth.js
│   ├── db.js
│   ├── helpers.js
│   ├── landing.js
│   └── router.js
├── landing-page/
│   └── index.html
├── sql_server/
│   ├── 00_database.sql
│   ├── 01_Quản lý tài khoản.sql
│   ├── 02_Quản lý sách.sql
│   ├── 03_Quản lý yêu cầu nhận sách.sql
│   ├── 04_Quản lý tình nguyện viên.sql
│   ├── 05_Chia sẻ lại sách.sql
│   ├── 06_Quản trị hệ thống.sql
│   ├── 07_Thông báo.sql
│   ├── 08_Thống kê và báo cáo.sql
│   ├── 09_Nhật ký và bảo mật.sql
│   ├── 10_bo_sung.sql
│   ├── 11_stories.sql
│   ├── 12_doi_ten_bang_cot_tieng_viet.sql
│   └── run_all.sql
└── tree_goc_sach_sqlserver_complete.sql
```

### Các tệp JavaScript chính

| Tệp | Trách nhiệm |
|---|---|
| `js/app.js` | Render giao diện và xử lý nghiệp vụ các trang |
| `js/auth.js` | Đăng ký, đăng nhập, đăng xuất và kiểm tra vai trò |
| `js/router.js` | Điều hướng trang, tham số URL và kiểm tra quyền truy cập |
| `js/db.js` | Khởi tạo và thao tác dữ liệu trong `localStorage` |
| `js/helpers.js` | Hàm dùng chung như thông báo, định dạng dữ liệu và nhãn trạng thái |
| `js/landing.js` | Giao diện trang giới thiệu |

## Chạy ứng dụng

### Yêu cầu

- Node.js phiên bản **20 trở lên**.
- Không cần cài thư viện npm bổ sung cho phiên bản hiện tại.

### Chạy bằng Node.js

Mở Terminal hoặc PowerShell tại thư mục dự án, sau đó chạy:

```bash
npm start
```

Mở trình duyệt tại [http://localhost:3000](http://localhost:3000). Dừng server bằng `Ctrl+C` trong cửa sổ Terminal.

Server mặc định dùng cổng `3000` và có thể nhận cổng từ biến môi trường `PORT`.

### Chạy bằng Docker

Tại thư mục chứa `Dockerfile`, chạy:

```bash
docker build -t tree-goc-sach .
docker run --rm -p 3000:3000 tree-goc-sach
```

Sau đó mở [http://localhost:3000](http://localhost:3000). Cần cài Docker Desktop hoặc Docker Engine trước khi chạy các lệnh trên.

## Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Quản trị viên | `admin@toantin.edu.vn` | `admin123` |
| Sinh viên | `minh@toantin.edu.vn` | `123456` |
| Tình nguyện viên | `hieu@toantin.edu.vn` | `123456` |

Đây là tài khoản phục vụ trình diễn trên dữ liệu mẫu, không dùng làm tài khoản thật.

## Dữ liệu và giới hạn hiện tại

- Dữ liệu ứng dụng được lưu riêng trong `localStorage` trên từng trình duyệt. Dữ liệu không tự đồng bộ giữa người dùng, thiết bị hoặc trình duyệt.
- Xóa dữ liệu trang web trong trình duyệt có thể làm mất dữ liệu demo đã thay đổi.
- Đăng nhập và phân quyền hiện được xử lý ở phía trình duyệt, không thay thế cơ chế xác thực và phân quyền an toàn ở backend.
- Mật khẩu của bản demo được lưu phía trình duyệt; mã đặt lại mật khẩu demo được hiển thị ngay trong giao diện. Không nhập dữ liệu cá nhân hoặc mật khẩu thật.
- Muốn triển khai thành hệ thống nhiều người dùng cần bổ sung backend, xác thực phía server, kết nối cơ sở dữ liệu và cấu hình bảo mật phù hợp.

## SQL Server

Dự án có **hai cách triển khai SQL Server độc lập**. Chọn một cách phù hợp; không chạy cả hai bộ như thể chúng là một quy trình duy nhất.

### Bộ script theo phân hệ

Thư mục `sql_server/` chia cấu trúc thành các phân hệ `01`–`09`, cùng các phần bổ sung `10_bo_sung.sql` và `11_stories.sql`. Để chạy toàn bộ trên cơ sở dữ liệu mới:

1. Mở `sql_server/run_all.sql` bằng SQL Server Management Studio (SSMS).
2. Bật **Query > SQLCMD Mode**.
3. Chọn **Execute**. Script gọi lần lượt các tệp từ `00` đến `11`.

Bộ này tạo cơ sở dữ liệu `TREE_GocSach_Modular`. Chỉ chạy trên database thử nghiệm mới; không chạy lại trên database đang có dữ liệu hoặc các bảng của dự án. Có thể kiểm tra sau khi chạy:

```sql
USE [TREE_GocSach_Modular];
SELECT COUNT(*) AS tong_so_phan_he FROM dbo.danh_muc_phan_he;
SELECT * FROM dbo.v_stats_books;
SELECT * FROM dbo.v_stats_requests;
```

### Script tổng hợp

Tệp `tree_goc_sach_sqlserver_complete.sql` là một phương án độc lập tạo bộ cơ sở dữ liệu tổng hợp `TREE_GocSach`. Mở và thực thi tệp trong SSMS theo hướng dẫn trong nội dung script. **Cảnh báo:** script này xóa các bảng hiện có trong `TREE_GocSach` rồi tạo lại; chạy trên database đã có dữ liệu sẽ làm mất dữ liệu trong các bảng đó.

### Lưu ý khi chạy SQL

- Các bộ SQL chỉ tạo và thao tác dữ liệu trong SQL Server; chúng **không tự kết nối website**.
- Chỉ chạy trên database thử nghiệm mới và sao lưu trước khi thực thi. Đặc biệt, không chạy script tổng hợp trên `TREE_GocSach` đang cần giữ dữ liệu.
- `12_doi_ten_bang_cot_tieng_viet.sql` là script chuyển đổi dành cho database cũ, không thuộc `run_all.sql`. Mặc định script chạy ở chế độ xem trước với `@ApplyChanges = 0`; chỉ áp dụng thay đổi sau khi đã chọn đúng database và kiểm tra kết quả.

## Nhóm thực hiện

- Tô Nhật Minh
- Nguyễn Văn Ngọc Hảo
- Nguyễn Trung Hiếu
- Nguyễn Tiến Hùng
- Phạm Đỗ Thi Khánh
