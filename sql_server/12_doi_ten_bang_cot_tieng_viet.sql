-- Run once in each existing TREE SQL Server database.
-- Keep @ApplyChanges = 0 for a dry run; set it to 1 after reviewing the result.
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
DECLARE @ApplyChanges bit = 0;

IF DB_NAME() NOT IN (N'TREE_GocSach',N'TREE_GocSach_Modular')
    THROW 50000, N'Select TREE_GocSach or TREE_GocSach_Modular before running this migration.', 1;

DECLARE @TableMap TABLE (old_name sysname PRIMARY KEY,new_name sysname NOT NULL);
INSERT INTO @TableMap (old_name,new_name) VALUES
    (N'roles',N'vai_tro'),
    (N'users',N'nguoi_dung'),
    (N'sessions',N'phien_dang_nhap'),
    (N'password_resets',N'dat_lai_mat_khau'),
    (N'categories',N'danh_muc_sach'),
    (N'books',N'sach'),
    (N'book_edit_logs',N'lich_su_chinh_sua_sach'),
    (N'book_requests',N'yeu_cau_nhan_sach'),
    (N'request_status_logs',N'lich_su_trang_thai_yeu_cau'),
    (N'volunteer_profiles',N'ho_so_tinh_nguyen_vien'),
    (N'request_assignments',N'phan_cong_tinh_nguyen_vien'),
    (N'handovers',N'ban_giao_sach'),
    (N'handover_receipts',N'bien_nhan_ban_giao'),
    (N'handover_incidents',N'su_co_ban_giao'),
    (N'received_books',N'sach_da_nhan'),
    (N'book_lineage',N'lich_su_luan_chuyen_sach'),
    (N'permissions',N'quyen_han'),
    (N'role_permissions',N'quyen_han_vai_tro'),
    (N'system_settings',N'cau_hinh_he_thong'),
    (N'reports',N'bao_cao_vi_pham'),
    (N'notifications',N'thong_bao'),
    (N'module_catalog',N'danh_muc_phan_he'),
    (N'audit_logs',N'nhat_ky_hoat_dong'),
    (N'book_images',N'hinh_anh_sach'),
    (N'book_favorites',N'sach_yeu_thich'),
    (N'locations',N'dia_diem_ban_giao'),
    (N'handover_feedbacks',N'danh_gia_ban_giao'),
    (N'stories',N'cau_chuyen_goc_sach'),
    (N'story_likes',N'luot_thich_cau_chuyen'),
    (N'story_tags',N'the_cau_chuyen'),
    (N'story_tag_pivot',N'gan_the_cau_chuyen');
DECLARE @ColumnMap TABLE (old_table sysname,old_name sysname,new_name sysname,PRIMARY KEY(old_table,old_name));
INSERT INTO @ColumnMap (old_table,old_name,new_name) VALUES
    (N'audit_logs',N'id',N'ma'),
    (N'audit_logs',N'user_id',N'ma_nguoi_dung'),
    (N'audit_logs',N'action',N'hanh_dong'),
    (N'audit_logs',N'target_type',N'loai_doi_tuong'),
    (N'audit_logs',N'target_id',N'ma_doi_tuong'),
    (N'audit_logs',N'details',N'chi_tiet'),
    (N'audit_logs',N'ip_address',N'dia_chi_ip'),
    (N'audit_logs',N'user_agent',N'trinh_duyet'),
    (N'audit_logs',N'created_at',N'ngay_tao'),
    (N'book_edit_logs',N'id',N'ma'),
    (N'book_edit_logs',N'book_id',N'ma_sach'),
    (N'book_edit_logs',N'user_id',N'ma_nguoi_dung'),
    (N'book_edit_logs',N'old_status',N'trang_thai_cu'),
    (N'book_edit_logs',N'new_status',N'trang_thai_moi'),
    (N'book_edit_logs',N'change_details',N'chi_tiet_thay_doi'),
    (N'book_edit_logs',N'created_at',N'ngay_tao'),
    (N'book_favorites',N'id',N'ma'),
    (N'book_favorites',N'user_id',N'ma_nguoi_dung'),
    (N'book_favorites',N'book_id',N'ma_sach'),
    (N'book_favorites',N'created_at',N'ngay_tao'),
    (N'book_images',N'id',N'ma'),
    (N'book_images',N'book_id',N'ma_sach'),
    (N'book_images',N'image_url',N'duong_dan_anh'),
    (N'book_images',N'is_primary',N'la_anh_chinh'),
    (N'book_images',N'sort_order',N'thu_tu_sap_xep'),
    (N'book_images',N'created_at',N'ngay_tao'),
    (N'book_lineage',N'id',N'ma'),
    (N'book_lineage',N'received_book_id',N'ma_sach_da_nhan'),
    (N'book_lineage',N'book_id',N'ma_sach'),
    (N'book_lineage',N'from_user_id',N'ma_nguoi_gui'),
    (N'book_lineage',N'to_user_id',N'ma_nguoi_nhan'),
    (N'book_lineage',N'action',N'hanh_dong'),
    (N'book_lineage',N'note',N'ghi_chu'),
    (N'book_lineage',N'created_at',N'ngay_tao'),
    (N'book_requests',N'id',N'ma'),
    (N'book_requests',N'book_id',N'ma_sach'),
    (N'book_requests',N'requester_id',N'ma_nguoi_yeu_cau'),
    (N'book_requests',N'message',N'loi_nhan'),
    (N'book_requests',N'preferred_method',N'phuong_thuc_uu_tien'),
    (N'book_requests',N'preferred_time',N'thoi_gian_uu_tien'),
    (N'book_requests',N'status',N'trang_thai'),
    (N'book_requests',N'rejection_reason',N'ly_do_tu_choi'),
    (N'book_requests',N'cancellation_reason',N'ly_do_huy'),
    (N'book_requests',N'note',N'ghi_chu'),
    (N'book_requests',N'created_at',N'ngay_tao'),
    (N'book_requests',N'updated_at',N'ngay_cap_nhat'),
    (N'books',N'id',N'ma'),
    (N'books',N'title',N'tieu_de'),
    (N'books',N'author',N'tac_gia'),
    (N'books',N'category_id',N'ma_danh_muc'),
    (N'books',N'description',N'mo_ta'),
    (N'books',N'image_url',N'duong_dan_anh'),
    (N'books',N'condition',N'tinh_trang'),
    (N'books',N'quantity',N'so_luong'),
    (N'books',N'quantity_available',N'so_luong_con'),
    (N'books',N'owner_id',N'ma_chu_so_huu'),
    (N'books',N'status',N'trang_thai'),
    (N'books',N'handover_method',N'phuong_thuc_ban_giao'),
    (N'books',N'reject_reason',N'ly_do_tu_choi'),
    (N'books',N'approved_by',N'nguoi_duyet'),
    (N'books',N'approved_at',N'ngay_duyet'),
    (N'books',N'created_at',N'ngay_tao'),
    (N'books',N'updated_at',N'ngay_cap_nhat'),
    (N'categories',N'id',N'ma'),
    (N'categories',N'name',N'ten'),
    (N'categories',N'description',N'mo_ta'),
    (N'categories',N'created_at',N'ngay_tao'),
    (N'categories',N'updated_at',N'ngay_cap_nhat'),
    (N'handover_feedbacks',N'id',N'ma'),
    (N'handover_feedbacks',N'handover_id',N'ma_ban_giao'),
    (N'handover_feedbacks',N'from_user_id',N'ma_nguoi_gui'),
    (N'handover_feedbacks',N'to_user_id',N'ma_nguoi_nhan'),
    (N'handover_feedbacks',N'role_context',N'vai_tro_danh_gia'),
    (N'handover_feedbacks',N'rating',N'diem_danh_gia'),
    (N'handover_feedbacks',N'comment',N'nhan_xet'),
    (N'handover_feedbacks',N'created_at',N'ngay_tao'),
    (N'handover_incidents',N'id',N'ma'),
    (N'handover_incidents',N'request_id',N'ma_yeu_cau'),
    (N'handover_incidents',N'handover_id',N'ma_ban_giao'),
    (N'handover_incidents',N'incident_type',N'loai_su_co'),
    (N'handover_incidents',N'description',N'mo_ta'),
    (N'handover_incidents',N'evidence_url',N'duong_dan_bang_chung'),
    (N'handover_incidents',N'status',N'trang_thai'),
    (N'handover_incidents',N'resolution',N'ket_qua_xu_ly'),
    (N'handover_incidents',N'reported_by',N'nguoi_bao_cao'),
    (N'handover_incidents',N'resolved_by',N'nguoi_giai_quyet'),
    (N'handover_incidents',N'created_at',N'ngay_tao'),
    (N'handover_incidents',N'resolved_at',N'ngay_giai_quyet'),
    (N'handover_receipts',N'id',N'ma'),
    (N'handover_receipts',N'handover_id',N'ma_ban_giao'),
    (N'handover_receipts',N'receipt_code',N'ma_bien_nhan'),
    (N'handover_receipts',N'condition_note',N'ghi_chu_tinh_trang'),
    (N'handover_receipts',N'digital_signature',N'chu_ky_dien_tu'),
    (N'handover_receipts',N'completed_at',N'ngay_hoan_tat'),
    (N'handovers',N'id',N'ma'),
    (N'handovers',N'request_id',N'ma_yeu_cau'),
    (N'handovers',N'scheduled_at',N'thoi_gian_du_kien'),
    (N'handovers',N'actual_at',N'thoi_gian_thuc_te'),
    (N'handovers',N'location_text',N'dia_diem_khac'),
    (N'handovers',N'status',N'trang_thai'),
    (N'handovers',N'donor_confirmed_at',N'chu_so_huu_xac_nhan_luc'),
    (N'handovers',N'receiver_confirmed_at',N'nguoi_nhan_xac_nhan_luc'),
    (N'handovers',N'note',N'ghi_chu'),
    (N'handovers',N'created_at',N'ngay_tao'),
    (N'handovers',N'updated_at',N'ngay_cap_nhat'),
    (N'handovers',N'location_id',N'ma_dia_diem'),
    (N'locations',N'id',N'ma'),
    (N'locations',N'name',N'ten'),
    (N'locations',N'description',N'mo_ta'),
    (N'locations',N'building',N'toa_nha'),
    (N'locations',N'floor',N'tang'),
    (N'locations',N'is_active',N'dang_hoat_dong'),
    (N'locations',N'sort_order',N'thu_tu_sap_xep'),
    (N'locations',N'created_at',N'ngay_tao'),
    (N'locations',N'updated_at',N'ngay_cap_nhat'),
    (N'module_catalog',N'module_code',N'ma_mo_dun'),
    (N'module_catalog',N'subsystem',N'phan_he'),
    (N'module_catalog',N'function_name',N'ten_chuc_nang'),
    (N'module_catalog',N'module_name',N'ten_mo_dun'),
    (N'module_catalog',N'input_data',N'du_lieu_dau_vao'),
    (N'module_catalog',N'process_data',N'du_lieu_xu_ly'),
    (N'module_catalog',N'output_data',N'du_lieu_dau_ra'),
    (N'notifications',N'id',N'ma'),
    (N'notifications',N'user_id',N'ma_nguoi_dung'),
    (N'notifications',N'title',N'tieu_de'),
    (N'notifications',N'content',N'noi_dung'),
    (N'notifications',N'type',N'loai'),
    (N'notifications',N'related_type',N'loai_lien_quan'),
    (N'notifications',N'related_id',N'ma_lien_quan'),
    (N'notifications',N'is_read',N'da_doc'),
    (N'notifications',N'created_at',N'ngay_tao'),
    (N'notifications',N'read_at',N'ngay_doc'),
    (N'password_resets',N'id',N'ma'),
    (N'password_resets',N'user_id',N'ma_nguoi_dung'),
    (N'password_resets',N'token_hash',N'ma_bam_token'),
    (N'password_resets',N'expires_at',N'ngay_het_han'),
    (N'password_resets',N'used_at',N'ngay_su_dung'),
    (N'password_resets',N'created_at',N'ngay_tao'),
    (N'permissions',N'id',N'ma'),
    (N'permissions',N'code',N'ma_dinh_danh'),
    (N'permissions',N'name',N'ten'),
    (N'permissions',N'module',N'phan_he'),
    (N'received_books',N'id',N'ma'),
    (N'received_books',N'user_id',N'ma_nguoi_dung'),
    (N'received_books',N'original_request_id',N'ma_yeu_cau_goc'),
    (N'received_books',N'original_book_id',N'ma_sach_goc'),
    (N'received_books',N'title',N'tieu_de'),
    (N'received_books',N'author',N'tac_gia'),
    (N'received_books',N'category_id',N'ma_danh_muc'),
    (N'received_books',N'received_at',N'ngay_nhan'),
    (N'received_books',N'status',N'trang_thai'),
    (N'received_books',N'note',N'ghi_chu'),
    (N'reports',N'id',N'ma'),
    (N'reports',N'reporter_id',N'nguoi_bao_cao'),
    (N'reports',N'target_type',N'loai_doi_tuong'),
    (N'reports',N'target_id',N'ma_doi_tuong'),
    (N'reports',N'report_type',N'loai_bao_cao'),
    (N'reports',N'description',N'mo_ta'),
    (N'reports',N'evidence_url',N'duong_dan_bang_chung'),
    (N'reports',N'status',N'trang_thai'),
    (N'reports',N'resolution',N'ket_qua_xu_ly'),
    (N'reports',N'handled_by',N'nguoi_xu_ly'),
    (N'reports',N'created_at',N'ngay_tao'),
    (N'reports',N'updated_at',N'ngay_cap_nhat'),
    (N'reports',N'resolved_at',N'ngay_giai_quyet'),
    (N'request_assignments',N'id',N'ma'),
    (N'request_assignments',N'request_id',N'ma_yeu_cau'),
    (N'request_assignments',N'volunteer_id',N'ma_tinh_nguyen_vien'),
    (N'request_assignments',N'status',N'trang_thai'),
    (N'request_assignments',N'scheduled_at',N'thoi_gian_du_kien'),
    (N'request_assignments',N'note',N'ghi_chu'),
    (N'request_assignments',N'assigned_by',N'nguoi_phan_cong'),
    (N'request_assignments',N'created_at',N'ngay_tao'),
    (N'request_assignments',N'updated_at',N'ngay_cap_nhat'),
    (N'request_status_logs',N'id',N'ma'),
    (N'request_status_logs',N'request_id',N'ma_yeu_cau'),
    (N'request_status_logs',N'old_status',N'trang_thai_cu'),
    (N'request_status_logs',N'new_status',N'trang_thai_moi'),
    (N'request_status_logs',N'action_by',N'nguoi_thuc_hien'),
    (N'request_status_logs',N'note',N'ghi_chu'),
    (N'request_status_logs',N'created_at',N'ngay_tao'),
    (N'role_permissions',N'role_id',N'ma_vai_tro'),
    (N'role_permissions',N'permission_id',N'ma_quyen_han'),
    (N'roles',N'id',N'ma'),
    (N'roles',N'code',N'ma_dinh_danh'),
    (N'roles',N'name',N'ten'),
    (N'roles',N'description',N'mo_ta'),
    (N'roles',N'created_at',N'ngay_tao'),
    (N'sessions',N'id',N'ma'),
    (N'sessions',N'user_id',N'ma_nguoi_dung'),
    (N'sessions',N'ip_address',N'dia_chi_ip'),
    (N'sessions',N'user_agent',N'trinh_duyet'),
    (N'sessions',N'expires_at',N'ngay_het_han'),
    (N'sessions',N'created_at',N'ngay_tao'),
    (N'sessions',N'revoked_at',N'ngay_thu_hoi'),
    (N'stories',N'id',N'ma'),
    (N'stories',N'title',N'tieu_de'),
    (N'stories',N'slug',N'duong_dan'),
    (N'stories',N'content',N'noi_dung'),
    (N'stories',N'excerpt',N'tom_tat'),
    (N'stories',N'cover_image',N'anh_bia'),
    (N'stories',N'author_id',N'ma_tac_gia'),
    (N'stories',N'related_book_id',N'ma_sach_lien_quan'),
    (N'stories',N'status',N'trang_thai'),
    (N'stories',N'view_count',N'luot_xem'),
    (N'stories',N'like_count',N'luot_thich'),
    (N'stories',N'published_at',N'ngay_dang'),
    (N'stories',N'created_at',N'ngay_tao'),
    (N'stories',N'updated_at',N'ngay_cap_nhat'),
    (N'story_likes',N'id',N'ma'),
    (N'story_likes',N'story_id',N'ma_cau_chuyen'),
    (N'story_likes',N'user_id',N'ma_nguoi_dung'),
    (N'story_likes',N'created_at',N'ngay_tao'),
    (N'story_tag_pivot',N'story_id',N'ma_cau_chuyen'),
    (N'story_tag_pivot',N'tag_id',N'ma_the'),
    (N'story_tags',N'id',N'ma'),
    (N'story_tags',N'name',N'ten'),
    (N'story_tags',N'slug',N'duong_dan'),
    (N'story_tags',N'created_at',N'ngay_tao'),
    (N'system_settings',N'key',N'khoa'),
    (N'system_settings',N'value',N'gia_tri'),
    (N'system_settings',N'description',N'mo_ta'),
    (N'system_settings',N'updated_at',N'ngay_cap_nhat'),
    (N'users',N'id',N'ma'),
    (N'users',N'name',N'ten'),
    (N'users',N'student_id',N'ma_sinh_vien'),
    (N'users',N'email',N'thu_dien_tu'),
    (N'users',N'phone',N'so_dien_thoai'),
    (N'users',N'password_hash',N'mat_khau_ma_hoa'),
    (N'users',N'role_id',N'ma_vai_tro'),
    (N'users',N'status',N'trang_thai'),
    (N'users',N'avatar_url',N'duong_dan_anh_dai_dien'),
    (N'users',N'email_verified',N'email_da_xac_minh'),
    (N'users',N'created_at',N'ngay_tao'),
    (N'users',N'updated_at',N'ngay_cap_nhat'),
    (N'users',N'last_login_at',N'lan_dang_nhap_cuoi'),
    (N'volunteer_profiles',N'id',N'ma'),
    (N'volunteer_profiles',N'user_id',N'ma_nguoi_dung'),
    (N'volunteer_profiles',N'status',N'trang_thai'),
    (N'volunteer_profiles',N'available_times',N'thoi_gian_ranh'),
    (N'volunteer_profiles',N'support_area',N'khu_vuc_ho_tro'),
    (N'volunteer_profiles',N'contact_info',N'thong_tin_lien_he'),
    (N'volunteer_profiles',N'rejection_reason',N'ly_do_tu_choi'),
    (N'volunteer_profiles',N'approved_by',N'nguoi_duyet'),
    (N'volunteer_profiles',N'approved_at',N'ngay_duyet'),
    (N'volunteer_profiles',N'is_ready',N'san_sang_ho_tro'),
    (N'volunteer_profiles',N'created_at',N'ngay_tao'),
    (N'volunteer_profiles',N'updated_at',N'ngay_cap_nhat'),
    (N'book_requests',N'is_open',N'yeu_cau_dang_mo'),
    (N'book_requests',N'closed_request_id',N'ma_yeu_cau_da_dong');

IF NOT EXISTS (SELECT 1 FROM sys.tables t JOIN @TableMap m ON m.old_name=t.name WHERE t.schema_id=SCHEMA_ID(N'dbo'))
BEGIN
    PRINT N'No English-named TREE tables found; no changes were made.';
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @OriginalTables TABLE (old_name sysname PRIMARY KEY,new_name sysname NOT NULL);
    INSERT INTO @OriginalTables
    SELECT m.old_name,m.new_name FROM @TableMap m
    JOIN sys.tables t ON t.name=m.old_name AND t.schema_id=SCHEMA_ID(N'dbo');

    DECLARE @OriginalColumns TABLE (old_table sysname,old_name sysname,new_table sysname,new_name sysname,PRIMARY KEY(old_table,old_name));
    INSERT INTO @OriginalColumns
    SELECT c.old_table,c.old_name,t.new_name,c.new_name
    FROM @ColumnMap c JOIN @OriginalTables t ON t.old_name=c.old_table
    JOIN sys.tables st ON st.name=c.old_table AND st.schema_id=SCHEMA_ID(N'dbo')
    JOIN sys.columns sc ON sc.object_id=st.object_id AND sc.name=c.old_name AND sc.is_computed=0;

    DECLARE @Checks TABLE (table_name sysname,constraint_name sysname,definition nvarchar(max),is_disabled bit,is_not_trusted bit);
    INSERT INTO @Checks
    SELECT t.name,cc.name,cc.definition,cc.is_disabled,cc.is_not_trusted
    FROM sys.check_constraints cc JOIN sys.tables t ON t.object_id=cc.parent_object_id
    JOIN @OriginalTables ot ON ot.old_name=t.name WHERE t.schema_id=SCHEMA_ID(N'dbo');

    DECLARE @Computed TABLE (table_name sysname,column_name sysname,definition nvarchar(max),is_persisted bit);
    INSERT INTO @Computed
    SELECT t.name,c.name,c.definition,c.is_persisted
    FROM sys.computed_columns c JOIN sys.tables t ON t.object_id=c.object_id
    JOIN @OriginalTables ot ON ot.old_name=t.name WHERE t.schema_id=SCHEMA_ID(N'dbo');

    DECLARE @ForeignKeyCount int=(SELECT COUNT(*) FROM sys.foreign_keys fk JOIN sys.tables t ON t.object_id=fk.parent_object_id JOIN @OriginalTables ot ON ot.old_name=t.name);
    IF EXISTS (SELECT 1 FROM @TableMap m JOIN sys.tables oldt ON oldt.name=m.old_name AND oldt.schema_id=SCHEMA_ID(N'dbo') JOIN sys.tables newt ON newt.name=m.new_name AND newt.schema_id=SCHEMA_ID(N'dbo'))
        THROW 50001, N'Both old and translated table names exist; stop and inspect before migrating.', 1;
    IF EXISTS (SELECT 1 FROM sys.views v WHERE v.schema_id=SCHEMA_ID(N'dbo') AND v.name NOT IN (N'v_stats_books',N'v_stats_requests',N'v_stats_volunteers',N'v_stats_by_category') AND EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d JOIN @OriginalTables ot ON d.referenced_id=OBJECT_ID(N'dbo.'+QUOTENAME(ot.old_name)) WHERE d.referencing_id=v.object_id))
        THROW 50002, N'A custom view depends on the TREE tables. Update that view before renaming.', 1;

    DROP VIEW IF EXISTS dbo.v_stats_books;
    DROP VIEW IF EXISTS dbo.v_stats_requests;
    DROP VIEW IF EXISTS dbo.v_stats_volunteers;
    DROP VIEW IF EXISTS dbo.v_stats_by_category;

    DECLARE @HadOpenIndex bit=0,@HadFilteredOpenIndex bit=0;
    IF OBJECT_ID(N'dbo.book_requests',N'U') IS NOT NULL AND EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.book_requests') AND name=N'UQ_book_requests_one_open') SET @HadOpenIndex=1;
    IF OBJECT_ID(N'dbo.book_requests',N'U') IS NOT NULL AND EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'dbo.book_requests') AND name=N'UQ_book_requests_open') SET @HadFilteredOpenIndex=1;
    IF EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id JOIN sys.computed_columns cc ON cc.object_id=ic.object_id AND cc.column_id=ic.column_id WHERE i.object_id=OBJECT_ID(N'dbo.book_requests') AND i.name<>N'UQ_book_requests_one_open')
        THROW 50003, N'An unexpected index uses a computed request column; stop and inspect.', 1;
    IF EXISTS (SELECT 1 FROM sys.indexes i JOIN sys.tables t ON t.object_id=i.object_id JOIN @OriginalTables ot ON ot.old_name=t.name WHERE i.has_filter=1 AND i.name NOT IN (N'UQ_book_requests_open'))
        THROW 50007, N'An unexpected filtered index depends on a TREE table; stop and inspect.', 1;
    IF @HadOpenIndex=1 DROP INDEX UQ_book_requests_one_open ON dbo.book_requests;
    IF @HadFilteredOpenIndex=1 DROP INDEX UQ_book_requests_open ON dbo.book_requests;

    DECLARE @OldTable sysname,@NewTable sysname,@OldName sysname,@NewName sysname,@ConstraintName sysname,@ObjectName nvarchar(776),@Sql nvarchar(max),@Definition nvarchar(max),@NewDefinition nvarchar(max),@Persisted bit,@Disabled bit,@NotTrusted bit,@ComputedNewName sysname;
    DECLARE drop_checks CURSOR LOCAL FAST_FORWARD FOR SELECT table_name,constraint_name FROM @Checks;
    OPEN drop_checks; FETCH NEXT FROM drop_checks INTO @OldTable,@ConstraintName;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @Sql=N'ALTER TABLE dbo.'+QUOTENAME(@OldTable)+N' DROP CONSTRAINT '+QUOTENAME(@ConstraintName)+N';';
        EXEC sys.sp_executesql @Sql;
        FETCH NEXT FROM drop_checks INTO @OldTable,@ConstraintName;
    END;
    CLOSE drop_checks; DEALLOCATE drop_checks;

    DECLARE drop_computed CURSOR LOCAL FAST_FORWARD FOR SELECT table_name,column_name FROM @Computed;
    OPEN drop_computed; FETCH NEXT FROM drop_computed INTO @OldTable,@OldName;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @Sql=N'ALTER TABLE dbo.'+QUOTENAME(@OldTable)+N' DROP COLUMN '+QUOTENAME(@OldName)+N';';
        EXEC sys.sp_executesql @Sql;
        FETCH NEXT FROM drop_computed INTO @OldTable,@OldName;
    END;
    CLOSE drop_computed; DEALLOCATE drop_computed;

    DECLARE rename_tables CURSOR LOCAL FAST_FORWARD FOR SELECT old_name,new_name FROM @OriginalTables ORDER BY old_name;
    OPEN rename_tables; FETCH NEXT FROM rename_tables INTO @OldTable,@NewTable;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @ObjectName=N'dbo.'+QUOTENAME(@OldTable);
        EXEC sys.sp_rename @objname=@ObjectName,@newname=@NewTable,@objtype=N'OBJECT';
        FETCH NEXT FROM rename_tables INTO @OldTable,@NewTable;
    END;
    CLOSE rename_tables; DEALLOCATE rename_tables;

    DECLARE rename_columns CURSOR LOCAL FAST_FORWARD FOR SELECT old_table,old_name,new_table,new_name FROM @OriginalColumns ORDER BY old_table,old_name;
    OPEN rename_columns; FETCH NEXT FROM rename_columns INTO @OldTable,@OldName,@NewTable,@NewName;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SET @ObjectName=N'dbo.'+QUOTENAME(@NewTable)+N'.'+QUOTENAME(@OldName);
        EXEC sys.sp_rename @objname=@ObjectName,@newname=@NewName,@objtype=N'COLUMN';
        FETCH NEXT FROM rename_columns INTO @OldTable,@OldName,@NewTable,@NewName;
    END;
    CLOSE rename_columns; DEALLOCATE rename_columns;

    DECLARE rebuild_computed CURSOR LOCAL FAST_FORWARD FOR SELECT c.table_name,t.new_name,c.column_name,c.definition,c.is_persisted FROM @Computed c JOIN @TableMap t ON t.old_name=c.table_name;
    OPEN rebuild_computed; FETCH NEXT FROM rebuild_computed INTO @OldTable,@NewTable,@OldName,@Definition,@Persisted;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SELECT @ComputedNewName=new_name FROM @ColumnMap WHERE old_table=@OldTable AND old_name=@OldName;
        SET @NewDefinition=@Definition;
        DECLARE computed_columns CURSOR LOCAL FAST_FORWARD FOR SELECT old_name,new_name FROM @ColumnMap WHERE old_table=@OldTable;
        OPEN computed_columns; FETCH NEXT FROM computed_columns INTO @OldName,@NewName;
        WHILE @@FETCH_STATUS=0
        BEGIN
            SET @NewDefinition=REPLACE(@NewDefinition,N'['+@OldName+N']',N'['+@NewName+N']');
            FETCH NEXT FROM computed_columns INTO @OldName,@NewName;
        END;
        CLOSE computed_columns; DEALLOCATE computed_columns;
        SET @Sql=N'ALTER TABLE dbo.'+QUOTENAME(@NewTable)+N' ADD '+QUOTENAME(@ComputedNewName)+N' AS '+@NewDefinition+CASE WHEN @Persisted=1 THEN N' PERSISTED;' ELSE N';' END;
        EXEC sys.sp_executesql @Sql;
        FETCH NEXT FROM rebuild_computed INTO @OldTable,@NewTable,@OldName,@Definition,@Persisted;
    END;
    CLOSE rebuild_computed; DEALLOCATE rebuild_computed;

    IF @HadOpenIndex=1 CREATE UNIQUE INDEX UQ_book_requests_one_open ON dbo.yeu_cau_nhan_sach(ma_sach,ma_nguoi_yeu_cau,yeu_cau_dang_mo,ma_yeu_cau_da_dong);
    IF @HadFilteredOpenIndex=1 CREATE UNIQUE INDEX UQ_book_requests_open ON dbo.yeu_cau_nhan_sach(ma_sach,ma_nguoi_yeu_cau) WHERE trang_thai IN ('pending','accepted','arranging');

    DECLARE add_checks CURSOR LOCAL FAST_FORWARD FOR SELECT table_name,constraint_name,definition,is_disabled,is_not_trusted FROM @Checks;
    OPEN add_checks; FETCH NEXT FROM add_checks INTO @OldTable,@ConstraintName,@Definition,@Disabled,@NotTrusted;
    WHILE @@FETCH_STATUS=0
    BEGIN
        SELECT @NewTable=new_name FROM @TableMap WHERE old_name=@OldTable;
        SET @NewDefinition=@Definition;
        DECLARE check_columns CURSOR LOCAL FAST_FORWARD FOR SELECT old_name,new_name FROM @ColumnMap WHERE old_table=@OldTable;
        OPEN check_columns; FETCH NEXT FROM check_columns INTO @OldName,@NewName;
        WHILE @@FETCH_STATUS=0
        BEGIN
            SET @NewDefinition=REPLACE(@NewDefinition,N'['+@OldName+N']',N'['+@NewName+N']');
            FETCH NEXT FROM check_columns INTO @OldName,@NewName;
        END;
        CLOSE check_columns; DEALLOCATE check_columns;
        SET @Sql=N'ALTER TABLE dbo.'+QUOTENAME(@NewTable)+CASE WHEN @NotTrusted=1 THEN N' WITH NOCHECK' ELSE N' WITH CHECK' END+N' ADD CONSTRAINT '+QUOTENAME(@ConstraintName)+N' CHECK '+@NewDefinition+N';';
        EXEC sys.sp_executesql @Sql;
        IF @Disabled=1
        BEGIN
            SET @Sql=N'ALTER TABLE dbo.'+QUOTENAME(@NewTable)+N' NOCHECK CONSTRAINT '+QUOTENAME(@ConstraintName)+N';';
            EXEC sys.sp_executesql @Sql;
        END;
        FETCH NEXT FROM add_checks INTO @OldTable,@ConstraintName,@Definition,@Disabled,@NotTrusted;
    END;
    CLOSE add_checks; DEALLOCATE add_checks;

    EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_stats_books AS
SELECT
    COUNT(*) AS tong_so_sach,
    SUM(CASE WHEN trang_thai = ''active'' THEN 1 ELSE 0 END) AS sach_dang_chia_se,
    SUM(CASE WHEN trang_thai = ''pending'' THEN 1 ELSE 0 END) AS sach_cho_duyet,
    SUM(CASE WHEN trang_thai = ''hidden'' THEN 1 ELSE 0 END) AS sach_da_an,
    SUM(CASE WHEN trang_thai = ''exchanged'' THEN 1 ELSE 0 END) AS sach_da_trao,
    SUM(so_luong) AS tong_so_luong,
    SUM(so_luong_con) AS so_luong_con
FROM dbo.sach;';
    EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_stats_requests AS
SELECT COUNT(*) AS tong_so_yeu_cau,
       SUM(CASE WHEN trang_thai=''pending'' THEN 1 ELSE 0 END) AS cho_xu_ly,
       SUM(CASE WHEN trang_thai=''accepted'' THEN 1 ELSE 0 END) AS da_chap_nhan,
       SUM(CASE WHEN trang_thai=''waiting_volunteer'' THEN 1 ELSE 0 END) AS dang_cho_tinh_nguyen_vien,
       SUM(CASE WHEN trang_thai=''arranging'' THEN 1 ELSE 0 END) AS dang_sap_xep,
       SUM(CASE WHEN trang_thai=''scheduled'' THEN 1 ELSE 0 END) AS da_len_lich,
       SUM(CASE WHEN trang_thai=''handed_over'' THEN 1 ELSE 0 END) AS da_ban_giao,
       SUM(CASE WHEN trang_thai=''completed'' THEN 1 ELSE 0 END) AS da_hoan_tat,
       SUM(CASE WHEN trang_thai=''rejected'' THEN 1 ELSE 0 END) AS bi_tu_choi,
       SUM(CASE WHEN trang_thai=''cancelled'' THEN 1 ELSE 0 END) AS da_huy,
       SUM(CASE WHEN trang_thai=''incident'' THEN 1 ELSE 0 END) AS so_su_co,
       SUM(CASE WHEN trang_thai=''expired'' THEN 1 ELSE 0 END) AS het_han
FROM dbo.yeu_cau_nhan_sach;';
    EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_stats_volunteers AS
SELECT
    vp.ma AS ma_ho_so_tinh_nguyen_vien,
    u.ma AS ma_tinh_nguyen_vien,
    u.ten,
    u.ma_sinh_vien,
    vp.trang_thai,
    vp.san_sang_ho_tro,
    COUNT(ra.ma) AS tong_luot_phan_cong,
    SUM(CASE WHEN ra.trang_thai = ''completed'' THEN 1 ELSE 0 END) AS luot_phan_cong_hoan_tat,
    SUM(CASE WHEN ra.trang_thai = ''in_progress'' THEN 1 ELSE 0 END) AS luot_phan_cong_dang_thuc_hien
FROM dbo.ho_so_tinh_nguyen_vien vp
JOIN dbo.nguoi_dung u ON u.ma = vp.ma_nguoi_dung
LEFT JOIN dbo.phan_cong_tinh_nguyen_vien ra ON ra.ma_tinh_nguyen_vien = u.ma
GROUP BY vp.ma,u.ma,u.ten,u.ma_sinh_vien,vp.trang_thai,vp.san_sang_ho_tro;';
    EXEC sys.sp_executesql N'CREATE OR ALTER VIEW dbo.v_stats_by_category AS
SELECT
    c.ma,
    c.ten AS ten_danh_muc,
    COUNT(b.ma) AS tong_so_sach,
    SUM(CASE WHEN b.trang_thai = ''active'' THEN 1 ELSE 0 END) AS sach_dang_chia_se,
    SUM(CASE WHEN b.trang_thai = ''exchanged'' THEN 1 ELSE 0 END) AS sach_da_trao
FROM dbo.danh_muc_sach c
LEFT JOIN dbo.sach b ON b.ma_danh_muc = c.ma
GROUP BY c.ma,c.ten;';

    IF (SELECT COUNT(*) FROM sys.foreign_keys fk JOIN sys.tables t ON t.object_id=fk.parent_object_id JOIN @OriginalTables ot ON ot.new_name=t.name)<>@ForeignKeyCount
        THROW 50004, N'Foreign-key count changed during migration.', 1;
    IF EXISTS (SELECT 1 FROM @OriginalTables ot WHERE OBJECT_ID(N'dbo.'+QUOTENAME(ot.new_name),N'U') IS NULL)
        THROW 50005, N'A translated table is missing after migration.', 1;
    IF EXISTS (SELECT 1 FROM @OriginalColumns oc JOIN sys.tables t ON t.name=oc.new_table AND t.schema_id=SCHEMA_ID(N'dbo') JOIN sys.columns c ON c.object_id=t.object_id AND c.name=oc.old_name)
        THROW 50006, N'An old column name remains after migration.', 1;
    IF @ApplyChanges=1
    BEGIN
        COMMIT TRANSACTION;
        PRINT N'Vietnamese table and column names committed.';
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT N'Dry run passed; all changes rolled back. Set @ApplyChanges=1 to commit.';
    END;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
