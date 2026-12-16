# T.R.E.E – Hệ thống Quản lý Góc sách Khoa Toán–Tin

**Transfer – Retain – Evolve – Education**

---

## Cấu trúc dự án

```
TREE-ChiTiet/
├── index.html              ← Điểm vào ứng dụng
├── server.js               ← Web server tĩnh chạy bằng Node.js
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
├── tree_goc_sach_sqlserver_complete.sql
├── sql_server/
│   ├── 00_database.sql
│   ├── 01_Quản lý tài khoản.sql
│   ├── 02_Quản lý sách.sql
│   ├── ... (mỗi phân hệ/chức năng bổ sung một file)
│   └── run_all.sql
└── README.md
```

---

## Chức năng đã triển khai

| Phân hệ | Chức năng |
|---------|-----------|
| **1. Quản lý tài khoản** | Đăng ký, Đăng nhập, Đăng xuất, Hồ sơ, Đổi mật khẩu |
| **2. Quản lý sách** | Đăng sách, Xem kho, Tìm kiếm/lọc, Chi tiết, Ẩn bài |
| **3. Yêu cầu nhận sách** | Gửi yêu cầu, Hủy, Xác nhận/Từ chối, Bàn giao |
| **4. Tình nguyện viên** | Xem yêu cầu cần hỗ trợ, Xác nhận bàn giao |
| **5. Quản trị** | Duyệt sách, Quản lý tài khoản (khóa/mở, đổi role), Danh mục, Thống kê |
| **Giao diện SQL-like** | Header bảng dạng `SELECT * FROM ...` |

---

## Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---------|-------|----------|
| **Admin** | `admin@toantin.edu.vn` | `admin123` |
| **Sinh viên** | `minh@toantin.edu.vn` | `123456` |
| **Tình nguyện viên** | `hieu@toantin.edu.vn` | `123456` |

---

## Cách chạy

1. Cài Node.js nếu máy chưa có.
2. Mở PowerShell hoặc Terminal tại thư mục `TREE-ChiTiet`.
3. Chạy lệnh `node server.js`.
4. Mở trình duyệt tại [http://localhost:3000](http://localhost:3000).
5. Nhấn `Ctrl+C` trong cửa sổ lệnh để dừng server.

Dữ liệu hiện được lưu trong **localStorage** của trình duyệt.

### Mục M-3.1 – Đăng ký nhận sách

- Gửi yêu cầu chỉ khi đã đăng nhập, sách còn số lượng và người dùng không phải chủ sách.
- Lưu lời nhắn, phương thức và thời gian nhận dự kiến; yêu cầu bắt đầu ở trạng thái **Chờ xác nhận**.
- Ghi lịch sử trạng thái và gửi thông báo cho người yêu cầu lẫn người chia sẻ; thông báo xem được trong mục **Thông báo**.
- Người gửi có thể hủy khi yêu cầu đang **Chờ xác nhận**, **Đã xác nhận** hoặc **Đang sắp xếp bàn giao**; cần nhập lý do. Hệ thống lưu thời điểm/lý do, lịch sử và thông báo cho các bên.

---

## Cơ sở dữ liệu SQL Server

File SQL Server tổng hợp:

- `tree_goc_sach_sqlserver_complete.sql`

File này đã bao gồm:

- Cấu trúc database `TREE_GocSach`
- Vai trò, quyền và phân quyền RBAC
- Tài khoản, phiên đăng nhập và đặt lại mật khẩu
- Danh mục và sách
- Yêu cầu nhận sách, lịch sử trạng thái và phân công tình nguyện viên
- Bàn giao, biên nhận, sự cố
- Chia sẻ lại và lịch sử luân chuyển sách
- Báo cáo vi phạm
- Thông báo
- Nhật ký hoạt động và cấu hình hệ thống
- Các view thống kê
- Dữ liệu demo
- Danh mục đầy đủ 56 mô-đun `M-1.1.1` đến `M-9.2.3`

### Import bằng SQL Server Management Studio

1. Mở SSMS và kết nối SQL Server.
2. Chọn **File > Open > File**.
3. Mở `tree_goc_sach_sqlserver_complete.sql`.
4. Nhấn **Execute** hoặc bấm `F5`.
5. Kiểm tra database bằng câu lệnh:

```sql
USE [TREE_GocSach];
SELECT COUNT(*) AS tong_so_phan_he FROM dbo.danh_muc_phan_he;
SELECT * FROM dbo.danh_muc_phan_he ORDER BY ma_mo_dun;
SELECT * FROM dbo.v_stats_books;
SELECT * FROM dbo.v_stats_requests;
```

Ngoài file SQL Server tổng hợp ở trên, các script đã được tách thành từng file trong thư mục `sql_server/`:

- `01` đến `09`: mỗi file tương ứng một phân hệ; các câu lệnh `FOREIGN KEY` trong file thể hiện liên kết của các bảng thuộc phân hệ đó.
- `10_bo_sung.sql` và `11_stories.sql`: chức năng bổ sung.
- `run_all.sql`: chạy toàn bộ các file theo đúng thứ tự; cần bật **Query > SQLCMD Mode** trong SSMS trước khi Execute.

Để xem riêng cấu trúc và liên kết của một phân hệ, mở file tương ứng, ví dụ `sql_server/03_Quản lý yêu cầu nhận sách.sql`. Một số phân hệ tham chiếu bảng được tạo ở phân hệ trước, nên khi tạo database mới hãy chạy `run_all.sql` thay vì chỉ chạy một file riêng lẻ. Không chạy lại các file tạo bảng trên database đã có dữ liệu.

Database đang được giữ lại trong SQL Server là `TREE_GocSach_Modular`, gồm các bảng của cả bộ module và các chức năng bổ sung. File tổng hợp `tree_goc_sach_sqlserver_complete.sql` là một cách tạo database thay thế; không chạy file này nếu bạn muốn tiếp tục chỉ dùng một database.

Tên bảng và cột trong cả hai bộ SQL Server được viết bằng tiếng Việt không dấu. Nếu đã tạo database trước khi đổi tên, dùng script chuyển đổi `12_doi_ten_bang_cot_tieng_viet.sql` trong thư mục `sql_server`; chạy thử trước, rồi đặt `@ApplyChanges = 1` để áp dụng.

> **Lưu ý:** Website hiện chưa kết nối với SQL Server. SQL Server script chỉ tạo cấu trúc và dữ liệu trong database; ứng dụng web hiện vẫn lưu dữ liệu bằng `localStorage`. Muốn dùng database từ website cần bổ sung backend kết nối SQL Server.

---

## Công nghệ sử dụng

- HTML5
- CSS3 (Custom Properties, Flexbox, Grid, Responsive)
- JavaScript (ES6+) – Vanilla JS, không dùng framework
- localStorage mô phỏng database

---

## Nhóm thực hiện

- **Tô Nhật Minh** (Leader)
- Nguyễn Văn Ngọc Hảo
- Nguyễn Trung Hiếu
- Nguyễn Tiến Hùng
- Phạm Đỗ Thi Khánh
