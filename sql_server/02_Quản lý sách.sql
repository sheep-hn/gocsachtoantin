-- =====================================================
-- T.R.E.E - PHAN HE 2 - QUAN LY SACH
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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
    duong_dan_anh NVARCHAR(500) NULL,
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
