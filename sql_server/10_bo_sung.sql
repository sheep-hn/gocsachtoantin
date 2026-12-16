-- =====================================================
-- T.R.E.E - BO SUNG TINH NANG
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

-- 10.1 Anh sach va danh sach yeu thich
CREATE TABLE dbo.hinh_anh_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_sach INT NOT NULL,
    duong_dan_anh NVARCHAR(1000) NOT NULL,
    la_anh_chinh BIT NOT NULL CONSTRAINT DF_book_images_primary DEFAULT 0,
    thu_tu_sap_xep SMALLINT NOT NULL CONSTRAINT DF_book_images_sort DEFAULT 0,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_images_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_book_images_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma)
);
CREATE INDEX IX_book_images_book ON dbo.hinh_anh_sach(ma_sach);

INSERT dbo.hinh_anh_sach(ma_sach,duong_dan_anh,la_anh_chinh,thu_tu_sap_xep)
SELECT ma,duong_dan_anh,1,0 FROM dbo.sach
WHERE duong_dan_anh IS NOT NULL AND duong_dan_anh <> N'';

CREATE TABLE dbo.sach_yeu_thich (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung INT NOT NULL,
    ma_sach INT NOT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_book_favorites_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_book_favorites UNIQUE(ma_nguoi_dung,ma_sach),
    CONSTRAINT FK_book_favorites_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_book_favorites_book FOREIGN KEY (ma_sach) REFERENCES dbo.sach(ma)
);
CREATE INDEX IX_book_favorites_book ON dbo.sach_yeu_thich(ma_sach);

-- 10.2 Dia diem ban giao va danh gia sau ban giao
CREATE TABLE dbo.dia_diem_ban_giao (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ten NVARCHAR(100) NOT NULL,
    mo_ta NVARCHAR(255) NULL,
    toa_nha NVARCHAR(100) NULL,
    tang NVARCHAR(50) NULL,
    dang_hoat_dong BIT NOT NULL CONSTRAINT DF_locations_active DEFAULT 1,
    thu_tu_sap_xep SMALLINT NOT NULL CONSTRAINT DF_locations_sort DEFAULT 0,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_locations_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_locations_updated_at DEFAULT SYSUTCDATETIME()
);

INSERT dbo.dia_diem_ban_giao(ten,mo_ta,toa_nha,thu_tu_sap_xep) VALUES
(N'Thu vien Khoa',N'Tang 1 khu vuc doc sach',N'Nha A',1),
(N'Sanh Nha A',N'Gan cau thang chinh',N'Nha A',2),
(N'Phong doc sinh vien',N'Tang 2',N'Nha B',3),
(N'Cang tin sinh vien',N'Khu vuc ngoi cho',N'Nha C',4),
(N'Cong chinh truong',N'Gap ngoai cong',NULL,5),
(N'Ky tuc xa A',N'Gap tai sanh KTX A',N'KTX A',6),
(N'Khac',N'Dia diem tu thoa thuan',NULL,99);

ALTER TABLE dbo.ban_giao_sach ADD ma_dia_diem INT NULL;
ALTER TABLE dbo.ban_giao_sach ADD CONSTRAINT FK_handovers_location
    FOREIGN KEY (ma_dia_diem) REFERENCES dbo.dia_diem_ban_giao(ma);

CREATE TABLE dbo.danh_gia_ban_giao (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_ban_giao INT NOT NULL,
    ma_nguoi_gui INT NOT NULL,
    ma_nguoi_nhan INT NOT NULL,
    vai_tro_danh_gia NVARCHAR(20) NOT NULL
        CONSTRAINT CK_handover_feedback_role CHECK (vai_tro_danh_gia IN ('owner','receiver','volunteer')),
    diem_danh_gia TINYINT NOT NULL CONSTRAINT CK_handover_feedback_rating CHECK (diem_danh_gia BETWEEN 1 AND 5),
    nhan_xet NVARCHAR(MAX) NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_handover_feedback_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_handover_feedback UNIQUE(ma_ban_giao,ma_nguoi_gui,ma_nguoi_nhan),
    CONSTRAINT FK_handover_feedback_handover FOREIGN KEY (ma_ban_giao) REFERENCES dbo.ban_giao_sach(ma),
    CONSTRAINT FK_handover_feedback_from FOREIGN KEY (ma_nguoi_gui) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_handover_feedback_to FOREIGN KEY (ma_nguoi_nhan) REFERENCES dbo.nguoi_dung(ma)
);
CREATE INDEX IX_handover_feedback_to_user ON dbo.danh_gia_ban_giao(ma_nguoi_nhan);

-- 10.3 Mo rong luong trang thai yeu cau va rang buoc yeu cau dang mo
ALTER TABLE dbo.yeu_cau_nhan_sach DROP CONSTRAINT CK_request_status;
ALTER TABLE dbo.yeu_cau_nhan_sach ADD CONSTRAINT CK_request_status
    CHECK (trang_thai IN ('pending','accepted','rejected','cancelled','waiting_volunteer',
                      'arranging','scheduled','handed_over','completed','incident','expired'));
ALTER TABLE dbo.yeu_cau_nhan_sach ADD yeu_cau_dang_mo AS
    (CONVERT(bit, CASE WHEN trang_thai IN
        ('pending','accepted','waiting_volunteer','arranging','scheduled') THEN 1 ELSE 0 END)) PERSISTED;
ALTER TABLE dbo.yeu_cau_nhan_sach ADD ma_yeu_cau_da_dong AS
    (CASE WHEN trang_thai IN
        ('pending','accepted','waiting_volunteer','arranging','scheduled') THEN CONVERT(int,0) ELSE ma END) PERSISTED;
GO
CREATE UNIQUE INDEX UQ_book_requests_one_open
    ON dbo.yeu_cau_nhan_sach(ma_sach,ma_nguoi_yeu_cau,yeu_cau_dang_mo,ma_yeu_cau_da_dong);

IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh = 'book.favorite')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('book.favorite',N'Them/xoa sach yeu thich','book');
IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh = 'feedback.create')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('feedback.create',N'Gui danh gia sau ban giao','request');
IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh = 'location.manage')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('location.manage',N'Quan ly dia diem ban giao','admin');

INSERT dbo.quyen_han_vai_tro(ma_vai_tro,ma_quyen_han)
SELECT r.ma,p.ma FROM dbo.vai_tro r CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh IN ('student','volunteer')
  AND p.ma_dinh_danh IN ('book.favorite','feedback.create')
  AND NOT EXISTS (SELECT 1 FROM dbo.quyen_han_vai_tro rp WHERE rp.ma_vai_tro=r.ma AND rp.ma_quyen_han=p.ma);
INSERT dbo.quyen_han_vai_tro(ma_vai_tro,ma_quyen_han)
SELECT r.ma,p.ma FROM dbo.vai_tro r CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh='admin' AND p.ma_dinh_danh IN ('book.favorite','feedback.create','location.manage')
  AND NOT EXISTS (SELECT 1 FROM dbo.quyen_han_vai_tro rp WHERE rp.ma_vai_tro=r.ma AND rp.ma_quyen_han=p.ma);

GO
CREATE OR ALTER VIEW dbo.v_stats_requests AS
SELECT COUNT(*) AS tong_so_yeu_cau,
       SUM(CASE WHEN trang_thai='pending' THEN 1 ELSE 0 END) AS cho_xu_ly,
       SUM(CASE WHEN trang_thai='accepted' THEN 1 ELSE 0 END) AS da_chap_nhan,
       SUM(CASE WHEN trang_thai='waiting_volunteer' THEN 1 ELSE 0 END) AS dang_cho_tinh_nguyen_vien,
       SUM(CASE WHEN trang_thai='arranging' THEN 1 ELSE 0 END) AS dang_sap_xep,
       SUM(CASE WHEN trang_thai='scheduled' THEN 1 ELSE 0 END) AS da_len_lich,
       SUM(CASE WHEN trang_thai='handed_over' THEN 1 ELSE 0 END) AS da_ban_giao,
       SUM(CASE WHEN trang_thai='completed' THEN 1 ELSE 0 END) AS da_hoan_tat,
       SUM(CASE WHEN trang_thai='rejected' THEN 1 ELSE 0 END) AS bi_tu_choi,
       SUM(CASE WHEN trang_thai='cancelled' THEN 1 ELSE 0 END) AS da_huy,
       SUM(CASE WHEN trang_thai='incident' THEN 1 ELSE 0 END) AS so_su_co,
       SUM(CASE WHEN trang_thai='expired' THEN 1 ELSE 0 END) AS het_han
FROM dbo.yeu_cau_nhan_sach;
GO
