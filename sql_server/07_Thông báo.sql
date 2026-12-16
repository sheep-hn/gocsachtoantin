-- =====================================================
-- T.R.E.E - PHAN HE 7 - THONG BAO
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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

SET IDENTITY_INSERT dbo.thong_bao ON;
INSERT dbo.thong_bao(ma,ma_nguoi_dung,tieu_de,noi_dung,loai,loai_lien_quan,ma_lien_quan,da_doc)
VALUES
(1,2,N'Yeu cau nhan sach moi',N'Sinh vien Nguyen Van Ngoc Hao da gui yeu cau nhan Giai tich 1','request_created','request',1,0),
(2,1,N'Don dang ky tinh nguyen vien moi',N'Nguyen Trung Hieu da gui don dang ky tinh nguyen vien','volunteer_registered','volunteer_app',1,0);
SET IDENTITY_INSERT dbo.thong_bao OFF;
