-- =====================================================
-- T.R.E.E - CAU CHUYEN GOC SACH
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

CREATE TABLE dbo.cau_chuyen_goc_sach (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    tieu_de NVARCHAR(255) NOT NULL,
    duong_dan NVARCHAR(255) NOT NULL UNIQUE,
    noi_dung NVARCHAR(MAX) NOT NULL,
    tom_tat NVARCHAR(500) NULL,
    anh_bia NVARCHAR(500) NULL,
    ma_tac_gia INT NOT NULL,
    ma_sach_lien_quan INT NULL,
    trang_thai NVARCHAR(20) NOT NULL CONSTRAINT DF_stories_status DEFAULT 'draft'
        CONSTRAINT CK_stories_status CHECK (trang_thai IN ('draft','published','hidden')),
    luot_xem INT NOT NULL CONSTRAINT DF_stories_views DEFAULT 0,
    luot_thich INT NOT NULL CONSTRAINT DF_stories_likes DEFAULT 0,
    ngay_dang DATETIME2 NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_stories_created_at DEFAULT SYSUTCDATETIME(),
    ngay_cap_nhat DATETIME2 NOT NULL CONSTRAINT DF_stories_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_stories_author FOREIGN KEY (ma_tac_gia) REFERENCES dbo.nguoi_dung(ma),
    CONSTRAINT FK_stories_book FOREIGN KEY (ma_sach_lien_quan) REFERENCES dbo.sach(ma)
);
CREATE INDEX IX_stories_status ON dbo.cau_chuyen_goc_sach(trang_thai);
CREATE INDEX IX_stories_author ON dbo.cau_chuyen_goc_sach(ma_tac_gia);
CREATE INDEX IX_stories_published ON dbo.cau_chuyen_goc_sach(ngay_dang);

CREATE TABLE dbo.luot_thich_cau_chuyen (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ma_cau_chuyen INT NOT NULL,
    ma_nguoi_dung INT NOT NULL,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_story_likes_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_story_likes_story_user UNIQUE(ma_cau_chuyen,ma_nguoi_dung),
    CONSTRAINT FK_story_likes_story FOREIGN KEY (ma_cau_chuyen) REFERENCES dbo.cau_chuyen_goc_sach(ma),
    CONSTRAINT FK_story_likes_user FOREIGN KEY (ma_nguoi_dung) REFERENCES dbo.nguoi_dung(ma)
);

CREATE TABLE dbo.the_cau_chuyen (
    ma INT IDENTITY(1,1) PRIMARY KEY,
    ten NVARCHAR(50) NOT NULL UNIQUE,
    duong_dan NVARCHAR(50) NOT NULL UNIQUE,
    ngay_tao DATETIME2 NOT NULL CONSTRAINT DF_story_tags_created_at DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.gan_the_cau_chuyen (
    ma_cau_chuyen INT NOT NULL,
    ma_the INT NOT NULL,
    CONSTRAINT PK_story_tag_pivot PRIMARY KEY(ma_cau_chuyen,ma_the),
    CONSTRAINT FK_story_tag_pivot_story FOREIGN KEY (ma_cau_chuyen) REFERENCES dbo.cau_chuyen_goc_sach(ma),
    CONSTRAINT FK_story_tag_pivot_tag FOREIGN KEY (ma_the) REFERENCES dbo.the_cau_chuyen(ma)
);

INSERT dbo.the_cau_chuyen(ten,duong_dan) VALUES
(N'Chia se','chia-se'),(N'Ky niem','ky-niem'),(N'Tri an','tri-an'),
(N'Sach hay','sach-hay'),(N'Tinh nguyen','tinh-nguyen');

INSERT dbo.cau_chuyen_goc_sach(tieu_de,duong_dan,noi_dung,tom_tat,ma_tac_gia,ma_sach_lien_quan,trang_thai,luot_xem,luot_thich,ngay_dang)
VALUES
(N'Cuon Giai tich 1 da di qua 3 the he sinh vien',
 'cuon-giai-tich-1-da-di-qua-3-the-he-sinh-vien',
 N'<p>Mot cuon sach tiep tuc hanh trinh chia se tri thuc giua cac the he sinh vien.</p>',
 N'Cau chuyen ve cuon Giai tich 1 duoc chia se qua nhieu the he.',
 2,1,'published',128,24,DATEADD(day,-5,SYSUTCDATETIME())),
(N'Lan dau lam tinh nguyen vien ban giao sach',
 'lan-dau-lam-tinh-nguyen-vien-ban-giao-sach',
 N'<p>Trai nghiem ho tro ban giao sach dau tien tai Goc sach.</p>',
 N'Cau chuyen tinh nguyen vien ho tro ban giao sach.',
 4,2,'published',87,15,DATEADD(day,-2,SYSUTCDATETIME())),
(N'Vi sao minh chia se lai sach giao trinh',
 'vi-sao-minh-chia-se-lai-sach-giao-trinh',
 N'<p>Chia se sach giup giao trinh den voi nguoi dang can.</p>',
 N'Cau chuyen chia se sach giao trinh sau khi hoc xong.',
 3,NULL,'published',203,41,DATEADD(day,-8,SYSUTCDATETIME()));

INSERT dbo.gan_the_cau_chuyen(ma_cau_chuyen,ma_the) VALUES
(1,1),(1,2),(1,4),(2,1),(2,5),(3,1),(3,3);

IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh='story.create')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('story.create',N'Viet cau chuyen goc sach','story');
IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh='story.edit_own')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('story.edit_own',N'Sua cau chuyen cua minh','story');
IF NOT EXISTS (SELECT 1 FROM dbo.quyen_han WHERE ma_dinh_danh='story.manage')
    INSERT dbo.quyen_han(ma_dinh_danh,ten,phan_he) VALUES ('story.manage',N'Quan ly cau chuyen','admin');

INSERT dbo.quyen_han_vai_tro(ma_vai_tro,ma_quyen_han)
SELECT r.ma,p.ma FROM dbo.vai_tro r CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh IN ('student','volunteer') AND p.ma_dinh_danh IN ('story.create','story.edit_own')
  AND NOT EXISTS (SELECT 1 FROM dbo.quyen_han_vai_tro rp WHERE rp.ma_vai_tro=r.ma AND rp.ma_quyen_han=p.ma);
INSERT dbo.quyen_han_vai_tro(ma_vai_tro,ma_quyen_han)
SELECT r.ma,p.ma FROM dbo.vai_tro r CROSS JOIN dbo.quyen_han p
WHERE r.ma_dinh_danh='admin' AND p.ma_dinh_danh IN ('story.create','story.edit_own','story.manage')
  AND NOT EXISTS (SELECT 1 FROM dbo.quyen_han_vai_tro rp WHERE rp.ma_vai_tro=r.ma AND rp.ma_quyen_han=p.ma);
GO
