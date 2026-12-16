-- =====================================================
-- T.R.E.E - PHAN HE 5 - CHIA SE LAI SACH
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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
