-- =====================================================
-- T.R.E.E - PHAN HE 9 - NHAT KY VA BAO MAT
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

CREATE TABLE dbo.danh_muc_phan_he (
    ma_mo_dun NVARCHAR(20) PRIMARY KEY,
    phan_he NVARCHAR(255) NULL,
    ten_chuc_nang NVARCHAR(255) NULL,
    ten_mo_dun NVARCHAR(255) NULL,
    du_lieu_dau_vao NVARCHAR(MAX) NULL,
    du_lieu_xu_ly NVARCHAR(MAX) NULL,
    du_lieu_dau_ra NVARCHAR(MAX) NULL
);

CREATE TABLE dbo.nhat_ky_hoat_dong (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NULL,
    hanh_dong NVARCHAR(100) NOT NULL,
    loai_doi_tuong NVARCHAR(50) NULL,
    ma_doi_tuong BIGINT NULL,
    chi_tiet NVARCHAR(MAX) NULL,
    dia_chi_ip NVARCHAR(45) NULL,
    trinh_duyet NVARCHAR(500) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_audit_logs_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_audit_logs_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE SET NULL
);
CREATE INDEX IX_audit_logs_user ON dbo.nhat_ky_hoat_dong(ma_nguoi_dung);
CREATE INDEX IX_audit_logs_action ON dbo.nhat_ky_hoat_dong(hanh_dong);
CREATE INDEX IX_audit_logs_created ON dbo.nhat_ky_hoat_dong(ngay_tao);

INSERT dbo.danh_muc_phan_he(ma_mo_dun, phan_he, ten_chuc_nang, ten_mo_dun, du_lieu_dau_vao, du_lieu_xu_ly, du_lieu_dau_ra)
VALUES
('M-1.1.1',N'1. Quản lý tài khoản',N'1.1. Truy cập hệ thống',N'Đăng ký tài khoản',N'Họ tên, mã sinh viên, email trường, số điện thoại, mật khẩu',N'Kiểm tra trường bắt buộc; kiểm tra định dạng email; kiểm tra mã sinh viên/email đã tồn tại; mã hóa mật khẩu và tạo tài khoản',N'Thông báo đăng ký thành công hoặc lỗi; tài khoản mới ở trạng thái chờ xác minh (nếu áp dụng)'),
('M-1.1.2',N'1. Quản lý tài khoản',N'1.1. Truy cập hệ thống',N'Đăng nhập',N'Email/mã sinh viên, mật khẩu',N'Đối chiếu thông tin đăng nhập; kiểm tra trạng thái tài khoản; tạo phiên đăng nhập và phân quyền theo vai trò',N'Màn hình trang chủ theo vai trò hoặc thông báo đăng nhập thất bại'),
('M-1.1.3',N'1. Quản lý tài khoản',N'1.1. Truy cập hệ thống',N'Đăng xuất',N'Phiên đăng nhập hiện tại',N'Hủy phiên đăng nhập và xóa thông tin phiên trên thiết bị',N'Thông báo đăng xuất thành công; trở về trang đăng nhập'),
('M-1.1.4',N'1. Quản lý tài khoản',N'1.1. Truy cập hệ thống',N'Quên/đặt lại mật khẩu',N'Email đã đăng ký',N'Kiểm tra tài khoản; gửi liên kết hoặc mã đặt lại; xác thực mã và lưu mật khẩu mới',N'Thông báo gửi hướng dẫn hoặc đặt lại mật khẩu thành công'),
('M-1.2.1',N'1. Quản lý tài khoản',N'1.2. Hồ sơ người dùng',N'Xem hồ sơ cá nhân',N'Mã người dùng đang đăng nhập',N'Truy vấn thông tin hồ sơ theo quyền truy cập',N'Họ tên, mã sinh viên, email, số điện thoại, vai trò, trạng thái tài khoản'),
('M-1.2.2',N'1. Quản lý tài khoản',N'1.2. Hồ sơ người dùng',N'Cập nhật hồ sơ',N'Thông tin hồ sơ mới, ảnh đại diện (nếu có)',N'Kiểm tra dữ liệu hợp lệ; cập nhật các trường được phép sửa',N'Thông báo cập nhật thành công; hồ sơ mới'),
('M-1.2.3',N'1. Quản lý tài khoản',N'1.2. Hồ sơ người dùng',N'Đổi mật khẩu',N'Mật khẩu hiện tại, mật khẩu mới, xác nhận mật khẩu',N'Xác thực mật khẩu hiện tại; kiểm tra độ mạnh và xác nhận; lưu mật khẩu mới đã mã hóa',N'Thông báo đổi mật khẩu thành công hoặc lý do thất bại'),
('M-2.1.1',N'2. Quản lý sách',N'2.1. Danh mục sách',N'Xem danh sách/danh mục sách',N'Từ khóa, danh mục, trạng thái sách, bộ lọc',N'Truy vấn danh sách sách; lọc theo danh mục, tình trạng và ngày đăng; sắp xếp kết quả',N'Danh sách sách phù hợp với bộ lọc'),
('M-2.1.2',N'2. Quản lý sách',N'2.1. Danh mục sách',N'Thêm danh mục sách',N'Tên danh mục, mô tả',N'Kiểm tra tên danh mục không trùng; lưu danh mục mới (quản trị viên)',N'Danh mục mới được thêm hoặc thông báo lỗi'),
('M-2.1.3',N'2. Quản lý sách',N'2.1. Danh mục sách',N'Cập nhật/xóa danh mục',N'Mã danh mục, tên/mô tả mới hoặc yêu cầu xóa',N'Kiểm tra quyền; kiểm tra sách đang thuộc danh mục; cập nhật hoặc từ chối xóa nếu đang được sử dụng',N'Danh mục được cập nhật/xóa hoặc thông báo lý do'),
('M-2.2.1',N'2. Quản lý sách',N'2.2. Đăng sách chia sẻ',N'Đăng sách mới',N'Tên sách, tác giả, danh mục, mô tả, tình trạng, số lượng, ảnh, hình thức bàn giao',N'Kiểm tra thông tin bắt buộc; lưu bài đăng ở trạng thái chờ duyệt hoặc công khai theo quy định',N'Mã bài đăng; thông báo đăng sách thành công/chờ duyệt'),
('M-2.2.2',N'2. Quản lý sách',N'2.2. Đăng sách chia sẻ',N'Chỉnh sửa thông tin sách',N'Mã bài đăng, thông tin cần sửa, ảnh mới (nếu có)',N'Kiểm tra chủ sở hữu và trạng thái bài đăng; cập nhật dữ liệu; yêu cầu duyệt lại nếu cần',N'Thông tin sách được cập nhật'),
('M-2.2.3',N'2. Quản lý sách',N'2.2. Đăng sách chia sẻ',N'Cập nhật số lượng/tình trạng',N'Mã bài đăng, số lượng còn lại, tình trạng sách',N'Kiểm tra số lượng hợp lệ; cập nhật số lượng và trạng thái còn sách/đã hết/đã trao',N'Trạng thái sách mới được hiển thị'),
('M-2.2.4',N'2. Quản lý sách',N'2.2. Đăng sách chia sẻ',N'Ẩn hoặc gỡ bài đăng của mình',N'Mã bài đăng, lý do gỡ (nếu có)',N'Xác minh người đăng; kiểm tra yêu cầu nhận sách đang xử lý; ẩn/gỡ bài theo quy định',N'Bài đăng chuyển sang trạng thái ẩn/gỡ'),
('M-2.3.1',N'2. Quản lý sách',N'2.3. Tìm kiếm sách',N'Tìm kiếm theo từ khóa',N'Tên sách, tác giả, từ khóa',N'Tìm kiếm trên tên sách, tác giả và mô tả; chỉ hiển thị bài đăng được phép xem',N'Danh sách kết quả tìm kiếm'),
('M-2.3.2',N'2. Quản lý sách',N'2.3. Tìm kiếm sách',N'Lọc và sắp xếp sách',N'Danh mục, tình trạng, ngày đăng, hình thức bàn giao',N'Áp dụng bộ lọc; sắp xếp theo độ phù hợp hoặc thời gian đăng',N'Danh sách sách sau lọc/sắp xếp'),
('M-2.3.3',N'2. Quản lý sách',N'2.3. Tìm kiếm sách',N'Xem chi tiết sách',N'Mã bài đăng',N'Truy vấn thông tin sách, người chia sẻ, tình trạng và hướng dẫn nhận sách',N'Trang chi tiết sách'),
('M-3.1.1',N'3. Quản lý yêu cầu nhận sách',N'3.1. Đăng ký nhận sách',N'Gửi yêu cầu nhận sách',N'Mã bài đăng, lời nhắn, phương thức/thời gian nhận dự kiến',N'Kiểm tra đăng nhập, số lượng còn, người yêu cầu không phải chủ bài đăng; tạo yêu cầu với trạng thái ban đầu ''Chờ xác nhận''; ghi nhận thời gian tạo và lịch sử trạng thái',N'Mã yêu cầu; trạng thái ''Chờ xác nhận''; thông báo gửi yêu cầu thành công cho người yêu cầu và người chia sẻ'),
('M-3.1.2',N'3. Quản lý yêu cầu nhận sách',N'3.1. Đăng ký nhận sách',N'Hủy yêu cầu nhận sách',N'Mã yêu cầu, lý do hủy',N'Kiểm tra người gửi yêu cầu và trạng thái hiện tại; chỉ cho phép hủy khi trạng thái thuộc [''Chờ xác nhận'', ''Đã xác nhận'', ''Đang sắp xếp bàn giao'']; cập nhật trạng thái thành ''Đã hủy''; ghi nhận lý do và thời gian hủy',N'Yêu cầu chuyển sang trạng thái ''Đã hủy''; cập nhật số lượng giữ chỗ (nếu có); thông báo cho các bên liên quan'),
('M-3.2.1',N'3. Quản lý yêu cầu nhận sách',N'3.2. Xử lý yêu cầu',N'Người chia sẻ xác nhận/từ chối',N'Mã yêu cầu, lựa chọn xác nhận/từ chối, ghi chú',N'Kiểm tra quyền của người đăng; cập nhật trạng thái thành ''Đã xác nhận'' hoặc ''Bị từ chối''; ghi nhận lý do nếu từ chối; lưu lịch sử thay đổi trạng thái',N'Thông báo kết quả cho người yêu cầu; trạng thái yêu cầu được cập nhật tương ứng'),
('M-3.2.2',N'3. Quản lý yêu cầu nhận sách',N'3.2. Xử lý yêu cầu',N'Xem danh sách yêu cầu',N'Mã người dùng, bộ lọc trạng thái, khoảng thời gian',N'Truy vấn các yêu cầu do người dùng gửi/nhận hoặc được phân công hỗ trợ',N'Danh sách yêu cầu theo quyền và bộ lọc'),
('M-3.2.3',N'3. Quản lý yêu cầu nhận sách',N'3.2. Xử lý yêu cầu',N'Theo dõi trạng thái yêu cầu',N'Mã yêu cầu',N'Lấy trạng thái hiện tại và toàn bộ lịch sử thay đổi trạng thái (thời gian, người thực hiện, trạng thái cũ → mới, ghi chú)',N'Trạng thái hiện tại và lịch sử xử lý đầy đủ của yêu cầu'),
('M-4.1.1',N'4. Quản lý tình nguyện viên',N'4.1. Hồ sơ tình nguyện viên',N'Đăng ký làm tình nguyện viên',N'Mã sinh viên, thông tin liên hệ, thời gian có thể hỗ trợ, khu vực hỗ trợ',N'Kiểm tra dữ liệu; ghi nhận đơn đăng ký; chuyển quản trị viên xét duyệt',N'Thông báo tiếp nhận đơn; trạng thái chờ duyệt'),
('M-4.1.2',N'4. Quản lý tình nguyện viên',N'4.1. Hồ sơ tình nguyện viên',N'Duyệt/từ chối tình nguyện viên',N'Mã đơn đăng ký, quyết định, ghi chú',N'Quản trị viên kiểm tra thông tin; cập nhật trạng thái và phân quyền nếu duyệt',N'Hồ sơ được duyệt/từ chối; thông báo cho người đăng ký'),
('M-4.1.3',N'4. Quản lý tình nguyện viên',N'4.1. Hồ sơ tình nguyện viên',N'Cập nhật hồ sơ và lịch hỗ trợ',N'Thông tin cá nhân, khung giờ, khu vực, trạng thái sẵn sàng',N'Kiểm tra quyền; cập nhật thông tin và lịch hỗ trợ',N'Hồ sơ/lịch hỗ trợ mới'),
('M-4.2.1',N'4. Quản lý tình nguyện viên',N'4.2. Hỗ trợ yêu cầu nhận sách',N'Xem yêu cầu được phân công',N'Mã tình nguyện viên, trạng thái, thời gian',N'Truy vấn các yêu cầu được giao hỗ trợ',N'Danh sách yêu cầu cần hỗ trợ'),
('M-4.2.2',N'4. Quản lý tình nguyện viên',N'4.2. Hỗ trợ yêu cầu nhận sách',N'Nhận/phân công hỗ trợ',N'Mã yêu cầu, mã tình nguyện viên, lịch dự kiến',N'Kiểm tra tình nguyện viên đang hoạt động và chưa quá tải; ghi nhận phân công',N'Thông tin phân công và thông báo cho các bên'),
('M-4.2.3',N'4. Quản lý tình nguyện viên',N'4.2. Hỗ trợ yêu cầu nhận sách',N'Cập nhật tiến độ hỗ trợ',N'Mã yêu cầu, trạng thái mới, ghi chú',N'Kiểm tra trạng thái hợp lệ; lưu thời gian, người cập nhật và ghi chú',N'Tiến độ hỗ trợ mới được hiển thị'),
('M-4.3.1',N'4. Quản lý tình nguyện viên',N'4.3. Bàn giao sách',N'Thống nhất thời gian/địa điểm',N'Mã yêu cầu, thời gian và địa điểm đề xuất',N'Ghi nhận lịch bàn giao; cập nhật trạng thái yêu cầu thành ''Đang sắp xếp bàn giao'' (nếu chưa); gửi thông báo để các bên xác nhận',N'Lịch bàn giao được cập nhật; trạng thái yêu cầu phản ánh giai đoạn sắp xếp bàn giao'),
('M-4.3.2',N'4. Quản lý tình nguyện viên',N'4.3. Bàn giao sách',N'Xác nhận bàn giao',N'Mã yêu cầu, xác nhận của người chia sẻ/người nhận, ghi chú tình trạng',N'Đối chiếu thông tin; ghi nhận thời điểm bàn giao; cập nhật trạng thái yêu cầu thành ''Đã bàn giao''; cập nhật số lượng và trạng thái sách tương ứng',N'Biên nhận bàn giao; yêu cầu chuyển sang trạng thái ''Đã bàn giao'''),
('M-4.3.3',N'4. Quản lý tình nguyện viên',N'4.3. Bàn giao sách',N'Ghi nhận sự cố bàn giao',N'Mã yêu cầu, loại sự cố, mô tả, hình ảnh minh chứng (nếu có)',N'Lưu sự cố; cập nhật trạng thái yêu cầu thành ''Có sự cố''; thông báo quản trị viên; đánh dấu yêu cầu cần xử lý',N'Mã báo cáo sự cố; trạng thái yêu cầu ''Có sự cố'' và trạng thái xử lý sự cố'),
('M-5.1.1',N'5. Chia sẻ lại sách',N'5.1. Quản lý sách đã nhận',N'Xem sách đã nhận',N'Mã người dùng, bộ lọc trạng thái',N'Truy vấn các sách người dùng đã nhận',N'Danh sách sách đã nhận'),
('M-5.1.2',N'5. Chia sẻ lại sách',N'5.1. Quản lý sách đã nhận',N'Đăng chia sẻ lại sách',N'Mã sách đã nhận, mô tả mới, tình trạng, số lượng, ảnh',N'Kiểm tra lịch sử nhận; tạo bài đăng mới liên kết với lịch sử sách trước đó',N'Bài đăng chia sẻ lại và trạng thái chờ duyệt/công khai'),
('M-5.1.3',N'5. Chia sẻ lại sách',N'5.1. Quản lý sách đã nhận',N'Theo dõi lịch sử chia sẻ',N'Mã sách hoặc mã người dùng',N'Truy vấn các lần đăng, nhận và chia sẻ lại theo chuỗi lịch sử',N'Lịch sử luân chuyển của sách'),
('M-6.1.1',N'6. Quản trị hệ thống',N'6.1. Quản lý tài khoản người dùng',N'Tra cứu danh sách tài khoản',N'Từ khóa, vai trò, trạng thái tài khoản',N'Quản trị viên tra cứu và lọc tài khoản theo thông tin, vai trò và trạng thái',N'Danh sách tài khoản phù hợp'),
('M-6.1.2',N'6. Quản trị hệ thống',N'6.1. Quản lý tài khoản người dùng',N'Khóa/mở khóa tài khoản',N'Mã người dùng, lý do, trạng thái mới',N'Kiểm tra quyền quản trị; cập nhật trạng thái; ghi nhật ký thao tác',N'Tài khoản được khóa/mở khóa; thông báo kết quả'),
('M-6.2.1',N'6. Quản trị hệ thống',N'6.2. Kiểm duyệt bài đăng',N'Duyệt/từ chối bài đăng sách',N'Mã bài đăng, quyết định duyệt/từ chối, ghi chú',N'Kiểm tra nội dung, ảnh và tính phù hợp; cập nhật trạng thái bài đăng',N'Bài đăng được duyệt hoặc từ chối kèm lý do'),
('M-6.2.2',N'6. Quản trị hệ thống',N'6.2. Kiểm duyệt bài đăng',N'Ẩn bài đăng vi phạm',N'Mã bài đăng, lý do vi phạm',N'Kiểm tra quyền quản trị; lưu lý do và thời điểm xử lý',N'Bài đăng bị ẩn; thông báo cho người đăng'),
('M-6.3.1',N'6. Quản trị hệ thống',N'6.3. Xử lý báo cáo vi phạm',N'Gửi báo cáo vi phạm',N'Đối tượng bị báo cáo, loại vi phạm, mô tả, minh chứng',N'Kiểm tra dữ liệu; tạo phiếu báo cáo và chuyển quản trị viên',N'Mã báo cáo; trạng thái chờ xử lý'),
('M-6.3.2',N'6. Quản trị hệ thống',N'6.3. Xử lý báo cáo vi phạm',N'Tiếp nhận và xử lý báo cáo',N'Mã báo cáo, kết quả xác minh, biện pháp xử lý',N'Quản trị viên xác minh; ghi nhận kết quả; cập nhật trạng thái và thông báo liên quan',N'Báo cáo đã xử lý và kết quả'),
('M-6.4.1',N'6. Quản trị hệ thống',N'6.4. Quản lý vai trò và quyền',N'Xem danh sách vai trò và quyền',N'Từ khóa, vai trò cần xem, danh sách quyền chức năng',N'Truy vấn các vai trò (sinh viên, tình nguyện viên, quản trị viên) và quyền tương ứng; hiển thị theo nhóm chức năng',N'Bảng vai trò và quyền được cấp'),
('M-6.4.2',N'6. Quản trị hệ thống',N'6.4. Quản lý vai trò và quyền',N'Cấp/thu hồi quyền chức năng',N'Vai trò/tài khoản mục tiêu, danh sách quyền cần cấp hoặc thu hồi',N'Kiểm tra quyền của người thao tác; xác nhận thay đổi; lưu cấu hình phân quyền và nhật ký; không cho phép tự tước quyền quản trị cuối cùng',N'Quyền được cập nhật; thông báo kết quả và lưu vết thay đổi'),
('M-6.5.1',N'6. Quản trị hệ thống',N'6.5. Giao diện quản trị',N'Truy cập trang quản trị',N'Tài khoản đăng nhập, vai trò, yêu cầu truy cập trang quản trị',N'Xác thực phiên đăng nhập; kiểm tra vai trò quản trị viên; từ chối truy cập nếu không đủ quyền',N'Hiển thị trang quản trị hoặc thông báo không có quyền'),
('M-6.5.2',N'6. Quản trị hệ thống',N'6.5. Giao diện quản trị',N'Hiển thị menu chức năng quản trị',N'Vai trò quản trị viên, danh sách chức năng được cấp quyền',N'Tạo menu điều hướng đến các chức năng quản trị; chỉ hiển thị chức năng được phép',N'Menu quản trị viên theo quyền được cấp'),
('M-6.5.3',N'6. Quản trị hệ thống',N'6.5. Giao diện quản trị',N'Xem trang tổng quan quản trị',N'Khoảng thời gian lọc, dữ liệu bài đăng, yêu cầu nhận sách, tài khoản và báo cáo',N'Tổng hợp số liệu chính và cảnh báo cần xử lý; cung cấp liên kết nhanh đến các danh sách quản trị',N'Bảng điều khiển quản trị gồm số liệu tổng quan, mục cần xử lý và lối tắt chức năng'),
('M-7.1.1',N'7. Thông báo',N'7.1. Thông báo hệ thống',N'Thông báo yêu cầu nhận sách',N'Sự kiện tạo/xác nhận/từ chối/hủy yêu cầu',N'Xác định người nhận thông báo; tạo thông báo và lưu thời gian',N'Thông báo trong hệ thống cho các bên liên quan'),
('M-7.1.2',N'7. Thông báo',N'7.1. Thông báo hệ thống',N'Thông báo lịch bàn giao',N'Lịch bàn giao mới hoặc lịch thay đổi',N'Gửi thông báo cho người chia sẻ, người nhận và tình nguyện viên được phân công',N'Thông tin lịch bàn giao hoặc thay đổi lịch'),
('M-7.1.3',N'7. Thông báo',N'7.1. Thông báo hệ thống',N'Xem thông báo',N'Mã người dùng, trạng thái đã đọc/chưa đọc',N'Truy vấn danh sách thông báo; cập nhật trạng thái đã đọc',N'Danh sách thông báo và trạng thái đọc'),
('M-8.1.1',N'8. Thống kê và báo cáo',N'8.1. Thống kê hoạt động hệ thống',N'Thống kê hoạt động chia sẻ sách',N'Khoảng thời gian, danh mục, trạng thái',N'Tổng hợp số bài đăng, sách đã trao, yêu cầu đang xử lý và sách chia sẻ lại',N'Bảng thống kê và biểu đồ tổng quan'),
('M-8.1.2',N'8. Thống kê và báo cáo',N'8.1. Thống kê hoạt động hệ thống',N'Thống kê hoạt động tình nguyện',N'Khoảng thời gian, mã tình nguyện viên, trạng thái yêu cầu',N'Tổng hợp số lượt hỗ trợ, bàn giao thành công và sự cố',N'Báo cáo hoạt động tình nguyện viên'),
('M-8.1.3',N'8. Thống kê và báo cáo',N'8.1. Thống kê hoạt động hệ thống',N'Xuất báo cáo thống kê',N'Loại báo cáo, khoảng thời gian, định dạng xuất',N'Tổng hợp dữ liệu theo bộ lọc; kiểm tra quyền; kết xuất tệp báo cáo (nếu triển khai)',N'Báo cáo hiển thị hoặc tệp được xuất'),
('M-9.1.1',N'9. Nhật ký và bảo mật',N'9.1. Nhật ký hoạt động',N'Ghi nhận thao tác quan trọng',N'Người thao tác, hành động, đối tượng, thời gian',N'Tự động ghi nhật ký đăng nhập, sửa/xóa bài, duyệt, khóa tài khoản, thay đổi quyền và bàn giao',N'Bản ghi nhật ký phục vụ kiểm tra'),
('M-9.1.2',N'9. Nhật ký và bảo mật',N'9.1. Nhật ký hoạt động',N'Tra cứu nhật ký hệ thống',N'Từ khóa, người thao tác, loại hành động, khoảng thời gian',N'Kiểm tra quyền quản trị; truy vấn và lọc nhật ký theo tiêu chí',N'Danh sách nhật ký phù hợp'),
('M-9.2.1',N'9. Nhật ký và bảo mật',N'9.2. Kiểm soát truy cập và bảo mật',N'Kiểm tra quyền truy cập',N'Tài khoản, vai trò, chức năng được yêu cầu',N'Đối chiếu vai trò và quyền đã cấu hình; thực hiện kiểm tra quyền trước khi cho phép thao tác',N'Cho phép truy cập hoặc thông báo không đủ quyền'),
('M-9.2.2',N'9. Nhật ký và bảo mật',N'9.2. Kiểm soát truy cập và bảo mật',N'Quản lý phiên đăng nhập',N'Thông tin phiên, thời gian đăng nhập, yêu cầu đăng xuất',N'Tạo, xác thực, hết hạn và hủy phiên; từ chối phiên không hợp lệ hoặc hết hạn',N'Phiên hợp lệ được duy trì hoặc bị kết thúc'),
('M-9.2.3',N'9. Nhật ký và bảo mật',N'9.2. Kiểm soát truy cập và bảo mật',N'Bảo vệ dữ liệu tài khoản',N'Mật khẩu, dữ liệu cá nhân và yêu cầu truy cập',N'Mã hóa mật khẩu; giới hạn truy cập dữ liệu cá nhân; kiểm tra và ghi nhận các thao tác nhạy cảm',N'Dữ liệu được bảo vệ; cảnh báo hoặc từ chối truy cập trái phép');
GO
