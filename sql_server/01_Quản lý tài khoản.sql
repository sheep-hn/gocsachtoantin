-- =====================================================
-- T.R.E.E - PHAN HE 1 - QUAN LY TAI KHOAN
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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

SET IDENTITY_INSERT dbo.vai_tro ON;
INSERT dbo.vai_tro(ma, ma_dinh_danh, ten, mo_ta) VALUES
(1, 'student', N'Sinh vien', N'Dang sach, tim sach va gui yeu cau nhan sach'),
(2, 'volunteer', N'Tinh nguyen vien', N'ho tro yeu cau va ban giao sach'),
(3, 'admin', N'Quan tri vien', N'Quan ly toan bo he thong');
SET IDENTITY_INSERT dbo.vai_tro OFF;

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
