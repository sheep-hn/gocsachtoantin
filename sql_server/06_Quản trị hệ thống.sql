-- =====================================================
-- T.R.E.E - PHAN HE 6 - QUAN TRI HE THONG
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

CREATE TABLE dbo.quyen_han (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_dinh_danh NVARCHAR(100) NOT NULL UNIQUE,
    ten NVARCHAR(150) NOT NULL,
    phan_he NVARCHAR(50) NOT NULL
);

CREATE TABLE dbo.quyen_han_vai_tro (
    ma_vai_tro TINYINT NOT NULL,
    ma_quyen_han INT NOT NULL,
    PRIMARY KEY (ma_vai_tro, ma_quyen_han),
    CONSTRAINT FK_role_permissions_role FOREIGN KEY (ma_vai_tro) REFERENCES dbo.vai_tro(ma) ON DELETE CASCADE,
    CONSTRAINT FK_role_permissions_permission FOREIGN KEY (ma_quyen_han) REFERENCES dbo.quyen_han(ma) ON DELETE CASCADE
);

CREATE TABLE dbo.cau_hinh_he_thong (
    [khoa] NVARCHAR(100) PRIMARY KEY,
    [gia_tri] NVARCHAR(MAX) NULL,
    mo_ta NVARCHAR(255) NULL,
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_system_settings_updated_at DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.bao_cao_vi_pham (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    nguoi_bao_cao INT NULL,
    loai_doi_tuong NVARCHAR(30) NOT NULL,
    ma_doi_tuong INT NOT NULL,
    loai_bao_cao NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(MAX) NOT NULL,
    duong_dan_bang_chung NVARCHAR(1000) NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_reports_status
        CHECK (trang_thai IN ('pending','investigating','resolved','rejected')),
    ket_qua_xu_ly NVARCHAR(MAX) NULL,
    nguoi_xu_ly INT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_reports_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_reports_updated_at DEFAULT SYSUTCDATETIME(),
    ngay_giai_quyet DATETIME2 NULL,
    CONSTRAINT FK_reports_reporter FOREIGN KEY (nguoi_bao_cao) REFERENCES dbo.nguoi_dung(ma) ON DELETE SET NULL,
    CONSTRAINT FK_reports_handler FOREIGN KEY (nguoi_xu_ly) REFERENCES dbo.nguoi_dung(ma)
);

INSERT dbo.quyen_han(ma_dinh_danh, ten, phan_he) VALUES
('auth.register','Dang ky tai khoan','auth'),
('auth.login','Dang nhap','auth'),
('auth.logout','Dang xuat','auth'),
('auth.reset_password','Dat lai mat khau','auth'),
('profile.view','Xem ho so','profile'),
('profile.update','Cap nhat ho so','profile'),
('profile.change_password','Doi mat khau','profile'),
('book.view','Xem va tim sach','book'),
('book.create','Dang sach','book'),
('book.edit_own','Sua sach cua minh','book'),
('book.remove_own','Go sach cua minh','book'),
('book.update_quantity','Cap nhat so luong sach','book'),
('category.manage','Quan ly danh muc','category'),
('request.create','Gui yeu cau nhan sach','request'),
('request.cancel','Huy yeu cau','request'),
('request.handle','Xu ly yeu cau sach cua minh','request'),
('request.track','Theo doi yeu cau','request'),
('volunteer.apply','Dang ky tinh nguyen vien','volunteer'),
('volunteer.approve','Duyet ho so tinh nguyen vien','volunteer'),
('volunteer.manage_profile','Cap nhat ho so ho tro','volunteer'),
('volunteer.assign','Phan cong ho tro','volunteer'),
('volunteer.support','Cap nhat ho tro va ban giao','volunteer'),
('reshare.view','Xem sach da nhan','share'),
('reshare.create','Dang chia se lai sach','share'),
('reshare.track','Theo doi lich su chia se','share'),
('user.manage','Quan ly tai khoan','admin'),
('book.approve','Kiem duyet sach','admin'),
('report.submit','Gui bao cao vi pham','report'),
('report.handle','Xu ly bao cao vi pham','admin'),
('permission.manage','Quan ly vai tro va quyen','admin'),
('dashboard.view','Xem trang tong quan quan tri','admin'),
('notification.view','Xem thong bao','notification'),
('stats.view','Xem thong ke','report'),
('stats.export','Xuat bao cao','report'),
('audit.view','Xem nhat ky he thong','security'),
('security.access_check','Kiem tra quyen truy cap','security'),
('session.manage','Quan ly phien dang nhap','security');

INSERT dbo.quyen_han_vai_tro(ma_vai_tro, ma_quyen_han)
SELECT r.ma, p.ma
FROM dbo.vai_tro r
CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh = 'student'
  AND p.ma_dinh_danh IN (
    'auth.register','auth.login','auth.logout','auth.reset_password',
    'profile.view','profile.update','profile.change_password','book.view',
    'book.create','book.edit_own','book.remove_own','book.update_quantity',
    'request.create','request.cancel','request.track','volunteer.apply',
    'reshare.view','reshare.create','reshare.track','report.submit',
    'notification.view'
  );

INSERT dbo.quyen_han_vai_tro(ma_vai_tro, ma_quyen_han)
SELECT r.ma, p.ma
FROM dbo.vai_tro r
CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh = 'volunteer'
  AND p.ma_dinh_danh IN (
    'auth.login','auth.logout','auth.reset_password','profile.view','profile.update',
    'profile.change_password','book.view','request.track','volunteer.manage_profile',
    'volunteer.support','reshare.view','reshare.create','reshare.track',
    'report.submit','notification.view','stats.view'
  );

INSERT dbo.quyen_han_vai_tro(ma_vai_tro, ma_quyen_han)
SELECT r.ma, p.ma
FROM dbo.vai_tro r
CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh = 'admin';

INSERT dbo.cau_hinh_he_thong([khoa],[gia_tri],mo_ta) VALUES
('site_name',N'T.R.E.E - Goc Sach Toan-Tin',N'Ten he thong'),
('require_book_approval','1',N'Bai dang sach can duyet'),
('max_active_requests','5',N'So yeu cau dang mo toi da cua mot sinh vien'),
('session_lifetime','86400',N'Thoi gian song phien tinh bang giay');
