# T.R.E.E SQL Server scripts

Bộ script này là bản T-SQL dành cho Microsoft SQL Server và SSMS. Các bản MySQL tham khảo đã được xóa theo yêu cầu.

## Chay

1. Script tao database moi `TREE_GocSach_Modular` va khong xoa database cu.
2. Trong SSMS, mo `run_all.sql`, bat **Query > SQLCMD Mode**, chon **Execute**.
3. Hoac chay tung file theo thu tu `00` den `11`.
4. Kiem tra:

```sql
USE TREE_GocSach_Modular;
SELECT COUNT(*) AS tong_so_phan_he FROM dbo.danh_muc_phan_he;
SELECT * FROM dbo.v_stats_books;
SELECT * FROM dbo.v_stats_requests;
```

Chin file module `01` den `09` da duoc dat ten theo dung phan he trong Excel:

| File | Phan he |
|---|---|
| `01_Quản lý tài khoản.sql` | Quản lý tài khoản |
| `02_Quản lý sách.sql` | Quản lý sách |
| `03_Quản lý yêu cầu nhận sách.sql` | Quản lý yêu cầu nhận sách |
| `04_Quản lý tình nguyện viên.sql` | Quản lý tình nguyện viên |
| `05_Chia sẻ lại sách.sql` | Chia sẻ lại sách |
| `06_Quản trị hệ thống.sql` | Quản trị hệ thống |
| `07_Thông báo.sql` | Thông báo |
| `08_Thống kê và báo cáo.sql` | Thống kê và báo cáo |
| `09_Nhật ký và bảo mật.sql` | Nhật ký và bảo mật |

`10_bo_sung.sql` va `11_stories.sql` la cac tinh nang bo sung, khong thuoc 9 phan he trong Excel.
Khong chay lai tren database da co cac bang nay; tao database moi hoac backup truoc khi thay the.

Phan he `03_Quản lý yêu cầu nhận sách.sql` bao gom M-3.1.1 gui yeu cau voi trang thai ban dau `pending` (Cho xac nhan), luu phuong thuc/thoi gian du kien va ghi lich su. M-3.1.2 cho phep nguoi gui huy khi yeu cau dang cho xac nhan, da xac nhan hoac dang sap xep ban giao; ly do huy duoc luu trong `ly_do_huy`, lich su trong `lich_su_trang_thai_yeu_cau`. Bang `thong_bao` dung de thong bao cho cac ben.

Gia tri trang thai trong SQL duoc hien thi trong ung dung nhu sau: `pending` = Cho xac nhan, `accepted` = Da xac nhan, `arranging` = Dang sap xep ban giao, `handed_over` = Da ban giao, `rejected` = Bi tu choi, `cancelled` = Da huy, `incident` = Co su co.

Tat ca ten bang va cot duoc viet bang tieng Viet khong dau. Neu da tao database bang bo cu, mo `12_doi_ten_bang_cot_tieng_viet.sql` trong SSMS, chon dung database, chay dry-run truoc; sau do doi `@ApplyChanges = 0` thanh `1` va chay lai de ap dung.

Mat khau demo trong seed la hash mau; backend Java can dung BCrypt tuong thich va nen doi truoc khi trien khai.
