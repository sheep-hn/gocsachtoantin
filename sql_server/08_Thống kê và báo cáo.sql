-- =====================================================
-- T.R.E.E - PHAN HE 8 - THONG KE VA BAO CAO
-- SQL Server / SSMS (T-SQL)
-- =====================================================
USE [TREE_GocSach_Modular];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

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
