-- =====================================================
-- T.R.E.E - PHAN HE 3 - QUAN LY YEU CAU NHAN SACH
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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

SET IDENTITY_INSERT dbo.yeu_cau_nhan_sach ON;
INSERT dbo.yeu_cau_nhan_sach(ma,ma_sach,ma_nguoi_yeu_cau,loi_nhan,phuong_thuc_uu_tien,thoi_gian_uu_tien,trang_thai,ghi_chu)
VALUES (1,1,3,N'Em can sach nay cho hoc ky toi',N'Truc tiep tai truong','2025-10-10T09:00:00','pending',N'');
SET IDENTITY_INSERT dbo.yeu_cau_nhan_sach OFF;

INSERT dbo.lich_su_trang_thai_yeu_cau(ma_yeu_cau,trang_thai_cu,trang_thai_moi,nguoi_thuc_hien,ghi_chu)
VALUES (1,NULL,'pending',3,N'Tao yeu cau nhan sach');
