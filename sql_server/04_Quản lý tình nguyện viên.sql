-- =====================================================
-- T.R.E.E - PHAN HE 4 - QUAN LY TINH NGUYEN VIEN
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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
    CONSTRAINT FK_handovers_request FOREIGN KEY (ma_yeu_cau) REFERENCES dbo.yeu_cau_nhan_sach(ma) ON DELETE CASCADE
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

SET IDENTITY_INSERT dbo.ho_so_tinh_nguyen_vien ON;
INSERT dbo.ho_so_tinh_nguyen_vien(ma,ma_nguoi_dung,trang_thai,khu_vuc_ho_tro,san_sang_ho_tro)
VALUES (1,4,'approved',N'Khu A - Khoa Toan-Tin',1);
SET IDENTITY_INSERT dbo.ho_so_tinh_nguyen_vien OFF;
