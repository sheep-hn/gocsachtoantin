
-- =====================================================
-- T.R.E.E - HE THONG QUAN LY GOC SACH TOAN-TIN
-- SQL Server / SSMS
-- Tong hop toi da cho cac mo dun M-1.1.1 den M-9.2.3
-- =====================================================

IF DB_ID(N'TREE_GocSach') IS NULL
BEGIN
    CREATE DATABASE [TREE_GocSach];
END;
GO

USE [TREE_GocSach];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SET NOCOUNT ON;
GO

-- =====================================================
-- XOA BANG CU THEO THU TU KHOA NGOAI
-- =====================================================
IF OBJECT_ID('dbo.lich_su_trang_thai_yeu_cau', 'U') IS NOT NULL DROP TABLE dbo.lich_su_trang_thai_yeu_cau;
IF OBJECT_ID('dbo.phan_cong_tinh_nguyen_vien', 'U') IS NOT NULL DROP TABLE dbo.phan_cong_tinh_nguyen_vien;
IF OBJECT_ID('dbo.su_co_ban_giao', 'U') IS NOT NULL DROP TABLE dbo.su_co_ban_giao;
IF OBJECT_ID('dbo.bien_nhan_ban_giao', 'U') IS NOT NULL DROP TABLE dbo.bien_nhan_ban_giao;
IF OBJECT_ID('dbo.ban_giao_sach', 'U') IS NOT NULL DROP TABLE dbo.ban_giao_sach;
IF OBJECT_ID('dbo.dia_diem_ban_giao', 'U') IS NOT NULL DROP TABLE dbo.dia_diem_ban_giao;
IF OBJECT_ID('dbo.sach_da_nhan', 'U') IS NOT NULL DROP TABLE dbo.sach_da_nhan;
IF OBJECT_ID('dbo.lich_su_luan_chuyen_sach', 'U') IS NOT NULL DROP TABLE dbo.lich_su_luan_chuyen_sach;
IF OBJECT_ID('dbo.yeu_cau_nhan_sach', 'U') IS NOT NULL DROP TABLE dbo.yeu_cau_nhan_sach;
IF OBJECT_ID('dbo.ho_so_tinh_nguyen_vien', 'U') IS NOT NULL DROP TABLE dbo.ho_so_tinh_nguyen_vien;
IF OBJECT_ID('dbo.sach_yeu_thich', 'U') IS NOT NULL DROP TABLE dbo.sach_yeu_thich;
IF OBJECT_ID('dbo.lich_su_chinh_sua_sach', 'U') IS NOT NULL DROP TABLE dbo.lich_su_chinh_sua_sach;
IF OBJECT_ID('dbo.hinh_anh_sach', 'U') IS NOT NULL DROP TABLE dbo.hinh_anh_sach;
IF OBJECT_ID('dbo.sach', 'U') IS NOT NULL DROP TABLE dbo.sach;
IF OBJECT_ID('dbo.danh_muc_sach', 'U') IS NOT NULL DROP TABLE dbo.danh_muc_sach;
IF OBJECT_ID('dbo.bao_cao_vi_pham', 'U') IS NOT NULL DROP TABLE dbo.bao_cao_vi_pham;
IF OBJECT_ID('dbo.thong_bao', 'U') IS NOT NULL DROP TABLE dbo.thong_bao;
IF OBJECT_ID('dbo.dat_lai_mat_khau', 'U') IS NOT NULL DROP TABLE dbo.dat_lai_mat_khau;
IF OBJECT_ID('dbo.phien_dang_nhap', 'U') IS NOT NULL DROP TABLE dbo.phien_dang_nhap;
IF OBJECT_ID('dbo.nhat_ky_hoat_dong', 'U') IS NOT NULL DROP TABLE dbo.nhat_ky_hoat_dong;
IF OBJECT_ID('dbo.quyen_han_vai_tro', 'U') IS NOT NULL DROP TABLE dbo.quyen_han_vai_tro;
IF OBJECT_ID('dbo.quyen_han', 'U') IS NOT NULL DROP TABLE dbo.quyen_han;
IF OBJECT_ID('dbo.danh_muc_phan_he', 'U') IS NOT NULL DROP TABLE dbo.danh_muc_phan_he;
IF OBJECT_ID('dbo.cau_hinh_he_thong', 'U') IS NOT NULL DROP TABLE dbo.cau_hinh_he_thong;
IF OBJECT_ID('dbo.nguoi_dung', 'U') IS NOT NULL DROP TABLE dbo.nguoi_dung;
IF OBJECT_ID('dbo.vai_tro', 'U') IS NOT NULL DROP TABLE dbo.vai_tro;
GO

-- 1. TAI KHOAN, VAI TRO VA QUYEN
CREATE TABLE dbo.vai_tro (
    ma TINYINT IDENTITY(1,1) PRIMARY KEY,
    ma_dinh_danh NVARCHAR(30) NOT NULL UNIQUE,
    ten NVARCHAR(50) NOT NULL,
    mo_ta NVARCHAR(255) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_roles_created_at DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.nguoi_dung (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ten NVARCHAR(100) NOT NULL,
    ma_sinh_vien NVARCHAR(20) NOT NULL UNIQUE,
    thu_dien_tu NVARCHAR(120) NOT NULL UNIQUE,
    so_dien_thoai NVARCHAR(15) NULL,
    mat_khau_ma_hoa NVARCHAR(255) NOT NULL,
    ma_vai_tro TINYINT NOT NULL CONSTRAINT DF_users_role DEFAULT 1,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT DF_users_status DEFAULT 'pending'
        CONSTRAINT CK_users_status CHECK (trang_thai IN ('pending','active','locked','deleted')),
    duong_dan_anh_dai_dien NVARCHAR(500) NULL,
    email_da_xac_minh BIT NOT NULL CONSTRAINT DF_users_email_verified DEFAULT 0,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_users_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_users_updated_at DEFAULT SYSUTCDATETIME(),
    lan_dang_nhap_cuoi DATETIME2 NULL,
    CONSTRAINT FK_users_role FOREIGN KEY (ma_vai_tro) REFERENCES dbo.vai_tro(ma)
);
CREATE INDEX IX_users_status ON dbo.nguoi_dung(trang_thai);
CREATE INDEX IX_users_role ON dbo.nguoi_dung(ma_vai_tro);

CREATE TABLE dbo.phien_dang_nhap (
    ma NVARCHAR(64) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    dia_chi_ip NVARCHAR(45) NULL,
    trinh_duyet NVARCHAR(500) NULL,
    ngay_het_han DATETIME2 NOT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_sessions_created_at DEFAULT SYSUTCDATETIME(),
    ngay_thu_hoi DATETIME2 NULL,
    CONSTRAINT FK_sessions_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE
);
CREATE INDEX IX_sessions_user ON dbo.phien_dang_nhap(ma_nguoi_dung);
CREATE INDEX IX_sessions_expires ON dbo.phien_dang_nhap(ngay_het_han);

CREATE TABLE dbo.dat_lai_mat_khau (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    ma_bam_token NVARCHAR(128) NOT NULL UNIQUE,
    ngay_het_han DATETIME2 NOT NULL,
    ngay_su_dung DATETIME2 NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_password_resets_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_password_resets_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE
);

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

-- 2. SACH VA DANH MUC
CREATE TABLE dbo.danh_muc_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ten NVARCHAR(100) NOT NULL UNIQUE,
    mo_ta NVARCHAR(500) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_categories_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_categories_updated_at DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    tieu_de NVARCHAR(255) NOT NULL,
    tac_gia NVARCHAR(150) NULL,
    ma_danh_muc INT NULL,
    mo_ta NVARCHAR(MAX) NULL,
    [tinh_trang] NVARCHAR(20) NOT NULL CONSTRAINT CK_books_condition
        CHECK ([tinh_trang] IN (N'Moi',N'Tot',N'Kha',N'Trung binh',N'Cu')),
    so_luong INT NOT NULL CONSTRAINT CK_books_quantity CHECK (so_luong >= 0),
    so_luong_con INT NOT NULL CONSTRAINT CK_books_available CHECK (so_luong_con >= 0),
    ma_chu_so_huu INT NOT NULL,
    trang_thai NVARCHAR(30) NOT NULL CONSTRAINT CK_books_status
        CHECK (trang_thai IN ('pending','active','hidden','out_of_stock','exchanged','rejected')),
    phuong_thuc_ban_giao NVARCHAR(255) NULL,
    ly_do_tu_choi NVARCHAR(500) NULL,
    nguoi_duyet INT NULL,
    ngay_duyet DATETIME2 NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_books_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_books_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_books_category FOREIGN KEY (ma_danh_muc) REFERENCES dbo.danh_muc_sach(ma) ON DELETE SET NULL,
    CONSTRAINT FK_books_owner FOREIGN KEY (ma_chu_so_huu) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE,
    CONSTRAINT FK_books_approver FOREIGN KEY (nguoi_duyet) REFERENCES dbo.nguoi_dung(ma)
);
CREATE INDEX IX_books_status ON dbo.sach(trang_thai);
CREATE INDEX IX_books_owner ON dbo.sach(ma_chu_so_huu);
CREATE INDEX IX_books_category ON dbo.sach(ma_danh_muc);
CREATE INDEX IX_books_title ON dbo.sach(tieu_de);
CREATE INDEX IX_books_author ON dbo.sach(tac_gia);
CREATE INDEX IX_books_created_at ON dbo.sach(ngay_tao);

CREATE TABLE dbo.hinh_anh_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_sach INT NOT NULL,
    duong_dan_anh NVARCHAR(1000) NOT NULL,
    la_anh_chinh BIT NOT NULL CONSTRAINT DF_book_images_primary DEFAULT 0,
    thu_tu_sap_xep SMALLINT NOT NULL CONSTRAINT DF_book_images_sort DEFAULT 0,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_images_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_book_images_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma) ON DELETE CASCADE
);

CREATE TABLE dbo.lich_su_chinh_sua_sach (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_sach INT NOT NULL,
    ma_nguoi_dung INT NULL,
    trang_thai_cu NVARCHAR(30) NULL,
    trang_thai_moi NVARCHAR(30) NULL,
    chi_tiet_thay_doi NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_edit_logs_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_book_edit_logs_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_book_edit_logs_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma)
);

CREATE TABLE dbo.sach_yeu_thich (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    ma_sach INT NOT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_favorites_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_book_favorites UNIQUE(ma_nguoi_dung, ma_sach),
    CONSTRAINT FK_book_favorites_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_book_favorites_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma)
);

-- 3. YEU CAU NHAN SACH
CREATE TABLE dbo.dia_diem_ban_giao (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ten NVARCHAR(200) NOT NULL,
    dia_chi NVARCHAR(500) NULL,
    dang_hoat_dong BIT NOT NULL CONSTRAINT DF_locations_active DEFAULT 1
);

CREATE TABLE dbo.ho_so_tinh_nguyen_vien (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL UNIQUE,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_volunteer_status
        CHECK (trang_thai IN ('pending','approved','rejected','inactive')),
    thoi_gian_ranh NVARCHAR(MAX) NULL,
    khu_vuc_ho_tro NVARCHAR(255) NULL,
    thong_tin_lien_he NVARCHAR(255) NULL,
    ly_do_tu_choi NVARCHAR(500) NULL,
    nguoi_duyet INT NULL,
    ngay_duyet DATETIME2 NULL,
    san_sang_ho_tro BIT NOT NULL CONSTRAINT DF_volunteer_ready DEFAULT 1,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_volunteer_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_volunteer_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_volunteer_profiles_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE,
    CONSTRAINT FK_volunteer_profiles_approver FOREIGN KEY (nguoi_duyet) REFERENCES dbo.nguoi_dung(ma)
);

CREATE TABLE dbo.yeu_cau_nhan_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_sach INT NOT NULL,
    ma_nguoi_yeu_cau INT NOT NULL,
    loi_nhan NVARCHAR(MAX) NULL,
    phuong_thuc_uu_tien NVARCHAR(255) NULL,
    thoi_gian_uu_tien DATETIME2 NULL,
    trang_thai NVARCHAR(30) NOT NULL CONSTRAINT CK_request_status
        CHECK (trang_thai IN ('pending','accepted','arranging','handed_over','rejected','cancelled','incident')),
    ly_do_tu_choi NVARCHAR(500) NULL,
    ly_do_huy NVARCHAR(500) NULL,
    ghi_chu NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_requests_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_book_requests_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_book_requests_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_book_requests_requester FOREIGN KEY (ma_nguoi_yeu_cau) REFERENCES dbo.nguoi_dung(ma)
);
CREATE UNIQUE INDEX UQ_book_requests_open
ON dbo.yeu_cau_nhan_sach(ma_sach, ma_nguoi_yeu_cau)
WHERE trang_thai IN ('pending','accepted','arranging');
CREATE INDEX IX_book_requests_status ON dbo.yeu_cau_nhan_sach(trang_thai);
CREATE INDEX IX_book_requests_requester ON dbo.yeu_cau_nhan_sach(ma_nguoi_yeu_cau);

CREATE TABLE dbo.lich_su_trang_thai_yeu_cau (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_yeu_cau INT NOT NULL,
    trang_thai_cu NVARCHAR(30) NULL,
    trang_thai_moi NVARCHAR(30) NOT NULL,
    nguoi_thuc_hien INT NULL,
    ghi_chu NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_request_status_logs_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_request_status_logs_request FOREIGN KEY (ma_yeu_cau) REFERENCES dbo.yeu_cau_nhan_sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_request_status_logs_user FOREIGN KEY (nguoi_thuc_hien) REFERENCES dbo.nguoi_dung(ma)
);

CREATE TABLE dbo.phan_cong_tinh_nguyen_vien (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_yeu_cau INT NOT NULL,
    ma_tinh_nguyen_vien INT NOT NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_assignment_status
        CHECK (trang_thai IN ('assigned','in_progress','completed','cancelled')),
    thoi_gian_du_kien DATETIME2 NULL,
    ghi_chu NVARCHAR(MAX) NULL,
    nguoi_phan_cong INT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_request_assignments_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_request_assignments_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_request_assignments_request FOREIGN KEY (ma_yeu_cau) REFERENCES dbo.yeu_cau_nhan_sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_request_assignments_volunteer FOREIGN KEY (ma_tinh_nguyen_vien) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_request_assignments_admin FOREIGN KEY (nguoi_phan_cong) REFERENCES dbo.nguoi_dung(ma)
);

CREATE TABLE dbo.ban_giao_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_yeu_cau INT NOT NULL,
    ma_dia_diem INT NULL,
    thoi_gian_du_kien DATETIME2 NULL,
    thoi_gian_thuc_te DATETIME2 NULL,
    dia_diem_khac NVARCHAR(255) NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_handover_status
        CHECK (trang_thai IN ('proposed','confirmed','completed','cancelled','incident')),
    chu_so_huu_xac_nhan_luc DATETIME2 NULL,
    nguoi_nhan_xac_nhan_luc DATETIME2 NULL,
    ghi_chu NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_handovers_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_handovers_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_handovers_request FOREIGN KEY (ma_yeu_cau) REFERENCES dbo.yeu_cau_nhan_sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_handovers_location FOREIGN KEY (ma_dia_diem) REFERENCES dbo.dia_diem_ban_giao(ma)
);

CREATE TABLE dbo.bien_nhan_ban_giao (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_ban_giao INT NOT NULL UNIQUE,
    ma_bien_nhan NVARCHAR(50) NOT NULL UNIQUE,
    ghi_chu_tinh_trang NVARCHAR(MAX) NULL,
    chu_ky_dien_tu NVARCHAR(500) NULL,
    ngay_hoan_tat DATETIME2 NOT NULL,
    CONSTRAINT FK_handover_receipts_handover FOREIGN KEY (ma_ban_giao) REFERENCES dbo.ban_giao_sach(ma) ON DELETE CASCADE
);

CREATE TABLE dbo.su_co_ban_giao (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_yeu_cau INT NOT NULL,
    ma_ban_giao INT NULL,
    loai_su_co NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(MAX) NOT NULL,
    duong_dan_bang_chung NVARCHAR(1000) NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_incident_status
        CHECK (trang_thai IN ('open','investigating','resolved','closed')),
    ket_qua_xu_ly NVARCHAR(MAX) NULL,
    nguoi_bao_cao INT NULL,
    nguoi_giai_quyet INT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_handover_incidents_created_at DEFAULT SYSUTCDATETIME(),
    ngay_giai_quyet DATETIME2 NULL,
    CONSTRAINT FK_handover_incidents_request FOREIGN KEY (ma_yeu_cau) REFERENCES dbo.yeu_cau_nhan_sach(ma) ON DELETE CASCADE,
    CONSTRAINT FK_handover_incidents_handover FOREIGN KEY (ma_ban_giao) REFERENCES dbo.ban_giao_sach(ma),
    CONSTRAINT FK_handover_incidents_reporter FOREIGN KEY (nguoi_bao_cao) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_handover_incidents_resolver FOREIGN KEY (nguoi_giai_quyet) REFERENCES dbo.nguoi_dung(ma)
);

-- 4. CHIA SE LAI VA THEO DOI NGUON GOC
CREATE TABLE dbo.sach_da_nhan (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    ma_yeu_cau_goc INT NULL,
    ma_sach_goc INT NULL,
    tieu_de NVARCHAR(255) NOT NULL,
    tac_gia NVARCHAR(150) NULL,
    ma_danh_muc INT NULL,
    ngay_nhan DATETIME2 NOT NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT CK_received_books_status
        CHECK (trang_thai IN ('keeping','re_shared','exchanged')),
    ghi_chu NVARCHAR(MAX) NULL,
    CONSTRAINT FK_received_books_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE,
    CONSTRAINT FK_received_books_request FOREIGN KEY (ma_yeu_cau_goc) REFERENCES dbo.yeu_cau_nhan_sach(ma),
    CONSTRAINT FK_received_books_book FOREIGN KEY (ma_sach_goc) REFERENCES dbo.sach(ma),
    CONSTRAINT FK_received_books_category FOREIGN KEY (ma_danh_muc) REFERENCES dbo.danh_muc_sach(ma)
);

CREATE TABLE dbo.lich_su_luan_chuyen_sach (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_sach_da_nhan INT NULL,
    ma_sach INT NULL,
    ma_nguoi_gui INT NULL,
    ma_nguoi_nhan INT NULL,
    hanh_dong NVARCHAR(30) NOT NULL,
    ghi_chu NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_lineage_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_book_lineage_received FOREIGN KEY (ma_sach_da_nhan) REFERENCES dbo.sach_da_nhan(ma),
    CONSTRAINT FK_book_lineage_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma),
    CONSTRAINT FK_book_lineage_from FOREIGN KEY (ma_nguoi_gui) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_book_lineage_to FOREIGN KEY (ma_nguoi_nhan) REFERENCES dbo.nguoi_dung(ma)
);

-- 5. BAO CAO VI PHAM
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

-- 6. THONG BAO
CREATE TABLE dbo.thong_bao (
    ma BIGINT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    tieu_de NVARCHAR(200) NOT NULL,
    noi_dung NVARCHAR(MAX) NOT NULL,
    loai NVARCHAR(50) NOT NULL,
    loai_lien_quan NVARCHAR(50) NULL,
    ma_lien_quan INT NULL,
    da_doc BIT NOT NULL CONSTRAINT DF_notifications_read DEFAULT 0,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_notifications_created_at DEFAULT SYSUTCDATETIME(),
    ngay_doc DATETIME2 NULL,
    CONSTRAINT FK_notifications_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma) ON DELETE CASCADE
);
CREATE INDEX IX_notifications_user ON dbo.thong_bao(ma_nguoi_dung);
CREATE INDEX IX_notifications_read ON dbo.thong_bao(ma_nguoi_dung, da_doc);
GO

-- =====================================================
-- SEED DU LIEU HE THONG
-- =====================================================
SET IDENTITY_INSERT dbo.vai_tro ON;
INSERT dbo.vai_tro(ma, ma_dinh_danh, ten, mo_ta) VALUES
(1, 'student', N'Sinh vien', N'Dang sach, tim sach va gui yeu cau nhan sach'),
(2, 'volunteer', N'Tinh nguyen vien', N'ho tro yeu cau va ban giao sach'),
(3, 'admin', N'Quan tri vien', N'Quan ly toan bo he thong');
SET IDENTITY_INSERT dbo.vai_tro OFF;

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

SET IDENTITY_INSERT dbo.nguoi_dung ON;
INSERT dbo.nguoi_dung(ma, ten, ma_sinh_vien, thu_dien_tu, so_dien_thoai, mat_khau_ma_hoa, ma_vai_tro, trang_thai, email_da_xac_minh)
VALUES
(1, N'Admin He thong', 'ADMIN001', 'admin@toantin.edu.vn', '0900000000',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 3, 'active', 1),
(2, N'To Nhac Minh', 'SV001', 'minh@toantin.edu.vn', '0911111111',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1, 'active', 1),
(3, N'Nguyen Van Ngoc Hao', 'SV002', 'hao@toantin.edu.vn', '0922222222',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1, 'active', 1),
(4, N'Nguyen Trung Hieu', 'SV003', 'hieu@toantin.edu.vn', '0933333333',
 '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 'active', 1);
SET IDENTITY_INSERT dbo.nguoi_dung OFF;

SET IDENTITY_INSERT dbo.danh_muc_sach ON;
INSERT dbo.danh_muc_sach(ma, ten, mo_ta) VALUES
(1, N'Toan hoc', N'Giai tich, Dai so, Xac suat thong ke, Hinh hoc'),
(2, N'Tin hoc', N'Lap trinh, Cau truc du lieu, Co so du lieu, Mang may tinh'),
(3, N'Vat ly', N'Co hoc, Dien tu, Quang hoc, Vat ly dai cuong'),
(4, N'Ngoai ngu', N'Tieng Anh chuyen nganh, IELTS, TOEIC'),
(5, N'Khac', N'Sach ky nang va sach tham khao khac');
SET IDENTITY_INSERT dbo.danh_muc_sach OFF;

SET IDENTITY_INSERT dbo.sach ON;
INSERT dbo.sach(ma,tieu_de,tac_gia,ma_danh_muc,mo_ta,[tinh_trang],so_luong,so_luong_con,ma_chu_so_huu,trang_thai,phuong_thuc_ban_giao,ngay_tao)
VALUES
(1, N'Giai tich 1', N'Nguyen Dinh Tri', 1, N'Sach giao trinh giai tich 1', N'Tot', 1, 1, 2, 'active', N'Truc tiep tai truong', SYSUTCDATETIME()),
(2, N'Cau truc du lieu va Giai thuat', N'Do Xuan Loi', 2, N'Sach dung mot hoc ky', N'Kha', 1, 1, 3, 'active', N'Giao tai khu A', SYSUTCDATETIME()),
(3, N'Lap trinh Python co ban', N'John Zelle', 2, N'Sach tieng Anh ban dich', N'Moi', 2, 2, 2, 'active', N'Truc tiep', SYSUTCDATETIME()),
(4, N'Xac suat thong ke', N'Dao Huu Ho', 1, N'Sach co bai tap giai san', N'Trung binh', 1, 1, 3, 'pending', N'Truc tiep', SYSUTCDATETIME());
SET IDENTITY_INSERT dbo.sach OFF;

SET IDENTITY_INSERT dbo.ho_so_tinh_nguyen_vien ON;
INSERT dbo.ho_so_tinh_nguyen_vien(ma,ma_nguoi_dung,trang_thai,khu_vuc_ho_tro,san_sang_ho_tro)
VALUES (1,4,'approved',N'Khu A - Khoa Toan-Tin',1);
SET IDENTITY_INSERT dbo.ho_so_tinh_nguyen_vien OFF;

SET IDENTITY_INSERT dbo.dia_diem_ban_giao ON;
INSERT dbo.dia_diem_ban_giao(ma,ten,dia_chi,dang_hoat_dong) VALUES
(1,N'Sanh Nha A',N'Khu A - Truong Dai hoc Khoa hoc Tu nhien',1),
(2,N'Thu vien',N'Thu vien Khoa Toan-Tin',1),
(3,N'Sanh Nha C',N'Khu C - Truong Dai hoc Khoa hoc Tu nhien',1);
SET IDENTITY_INSERT dbo.dia_diem_ban_giao OFF;

SET IDENTITY_INSERT dbo.yeu_cau_nhan_sach ON;
INSERT dbo.yeu_cau_nhan_sach(ma,ma_sach,ma_nguoi_yeu_cau,loi_nhan,phuong_thuc_uu_tien,thoi_gian_uu_tien,trang_thai,ghi_chu)
VALUES (1,1,3,N'Em can sach nay cho hoc ky toi',N'Truc tiep tai truong','2025-10-10T09:00:00','pending',N'');
SET IDENTITY_INSERT dbo.yeu_cau_nhan_sach OFF;

INSERT dbo.lich_su_trang_thai_yeu_cau(ma_yeu_cau,trang_thai_cu,trang_thai_moi,nguoi_thuc_hien,ghi_chu)
VALUES (1,NULL,'pending',3,N'Tao yeu cau nhan sach');

SET IDENTITY_INSERT dbo.thong_bao ON;
INSERT dbo.thong_bao(ma,ma_nguoi_dung,tieu_de,noi_dung,loai,loai_lien_quan,ma_lien_quan,da_doc)
VALUES
(1,2,N'Yeu cau nhan sach moi',N'Sinh vien Nguyen Van Ngoc Hao da gui yeu cau nhan Giai tich 1','request_created','request',1,0),
(2,1,N'Don dang ky tinh nguyen vien moi',N'Nguyen Trung Hieu da gui don dang ky tinh nguyen vien','volunteer_registered','volunteer_app',1,0);
SET IDENTITY_INSERT dbo.thong_bao OFF;

INSERT dbo.cau_hinh_he_thong([khoa],[gia_tri],mo_ta) VALUES
('site_name',N'T.R.E.E - Goc Sach Toan-Tin',N'Ten he thong'),
('require_book_approval','1',N'Bai dang sach can duyet'),
('max_active_requests','5',N'So yeu cau dang mo toi da cua mot sinh vien'),
('session_lifetime','86400',N'Thoi gian song phien tinh bang giay');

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

-- =====================================================
-- VIEW THONG KE CHO DASHBOARD VA BAO CAO
-- =====================================================
CREATE VIEW dbo.v_stats_books AS
SELECT
    COUNT(*) AS tong_so_sach,
    SUM(CASE WHEN trang_thai = 'active' THEN 1 ELSE 0 END) AS sach_dang_chia_se,
    SUM(CASE WHEN trang_thai = 'pending' THEN 1 ELSE 0 END) AS sach_cho_duyet,
    SUM(CASE WHEN trang_thai = 'hidden' THEN 1 ELSE 0 END) AS sach_da_an,
    SUM(CASE WHEN trang_thai = 'exchanged' THEN 1 ELSE 0 END) AS sach_da_trao,
    SUM(so_luong) AS tong_so_luong,
    SUM(so_luong_con) AS so_luong_con
FROM dbo.sach;
GO

CREATE VIEW dbo.v_stats_requests AS
SELECT
    COUNT(*) AS tong_so_yeu_cau,
    SUM(CASE WHEN trang_thai = 'pending' THEN 1 ELSE 0 END) AS yeu_cau_cho_xu_ly,
    SUM(CASE WHEN trang_thai = 'accepted' THEN 1 ELSE 0 END) AS yeu_cau_da_chap_nhan,
    SUM(CASE WHEN trang_thai = 'arranging' THEN 1 ELSE 0 END) AS yeu_cau_dang_sap_xep,
    SUM(CASE WHEN trang_thai = 'handed_over' THEN 1 ELSE 0 END) AS yeu_cau_da_ban_giao,
    SUM(CASE WHEN trang_thai = 'rejected' THEN 1 ELSE 0 END) AS yeu_cau_bi_tu_choi,
    SUM(CASE WHEN trang_thai = 'cancelled' THEN 1 ELSE 0 END) AS yeu_cau_da_huy,
    SUM(CASE WHEN trang_thai = 'incident' THEN 1 ELSE 0 END) AS yeu_cau_co_su_co
FROM dbo.yeu_cau_nhan_sach;
GO

CREATE VIEW dbo.v_stats_volunteers AS
SELECT
    vp.ma AS ma_ho_so_tinh_nguyen_vien,
    u.ma AS ma_tinh_nguyen_vien,
    u.ten,
    u.ma_sinh_vien,
    vp.trang_thai,
    vp.san_sang_ho_tro,
    COUNT(ra.ma) AS tong_luot_phan_cong,
    SUM(CASE WHEN ra.trang_thai = 'completed' THEN 1 ELSE 0 END) AS luot_phan_cong_hoan_tat,
    SUM(CASE WHEN ra.trang_thai = 'in_progress' THEN 1 ELSE 0 END) AS luot_phan_cong_dang_thuc_hien
FROM dbo.ho_so_tinh_nguyen_vien vp
JOIN dbo.nguoi_dung u ON u.ma = vp.ma_nguoi_dung
LEFT JOIN dbo.phan_cong_tinh_nguyen_vien ra ON ra.ma_tinh_nguyen_vien = u.ma
GROUP BY vp.ma,u.ma,u.ten,u.ma_sinh_vien,vp.trang_thai,vp.san_sang_ho_tro;
GO

CREATE VIEW dbo.v_stats_by_category AS
SELECT
    c.ma,
    c.ten AS ten_danh_muc,
    COUNT(b.ma) AS tong_so_sach,
    SUM(CASE WHEN b.trang_thai = 'active' THEN 1 ELSE 0 END) AS sach_dang_chia_se,
    SUM(CASE WHEN b.trang_thai = 'exchanged' THEN 1 ELSE 0 END) AS sach_da_trao
FROM dbo.danh_muc_sach c
LEFT JOIN dbo.sach b ON b.ma_danh_muc = c.ma
GROUP BY c.ma,c.ten;
GO

-- =====================================================
-- KIEM TRA MODULE
-- =====================================================
SELECT COUNT(*) AS total_modules FROM dbo.danh_muc_phan_he;
SELECT * FROM dbo.v_stats_books;
SELECT * FROM dbo.v_stats_requests;
