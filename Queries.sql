-- ==============================================================================
-- FILE: Queries.sql
-- MỤC ĐÍCH: Demo các câu lệnh truy vấn (Queries) nghiệp vụ, kiểm thử Trigger/Function và Phân tích Hiệu năng
-- HƯỚNG DẪN: Chạy các câu lệnh này sau khi đã chạy xong CreateTable.sql và InsertData.sql
-- ==============================================================================

-- ==============================================================================
-- QUERY 1: Tra cứu hành trình chi tiết (Timeline) của một đơn hàng cụ thể
-- Nghiệp vụ: Khách hàng nhập mã vận đơn để theo dõi hành trình lịch sử.
-- ==============================================================================
SELECT 
    v.ma_theo_doi,
    s.thoi_gian_su_kien,
    s.trang_thai as trang_thai_timeline,
    s.mo_ta_vi_tri,
    s.ghi_chu
FROM van_don v
JOIN su_kien_theo_doi s ON v.ma_van_don = s.ma_van_don
WHERE v.ma_theo_doi = 'VĐ-HN-HCMC-001'
ORDER BY s.thoi_gian_su_kien ASC;


-- ==============================================================================
-- QUERY 2: Báo cáo tài chính & Đối soát công nợ theo Khách hàng (Tối ưu hóa qua VIEW)
-- Nghiệp vụ: Lấy số liệu doanh thu và tình trạng thanh toán hóa đơn của từng khách hàng.
-- ==============================================================================
SELECT 
    ho_ten,
    ten_cong_ty,
    loai_khach_hang,
    tong_so_hoa_don,
    tong_doanh_thu_chua_thue,
    tong_thue_vat,
    tong_doanh_thu_da_thue,
    so_hoa_don_da_tra,
    so_hoa_don_chua_tra,
    so_hoa_don_qua_han
FROM v_bao_cao_doanh_thu_khach_hang
ORDER BY tong_doanh_thu_da_thue DESC;


-- ==============================================================================
-- QUERY 3: Truy vết hành trình các chặng vận chuyển thực tế của kiện hàng (Tối ưu hóa qua VIEW)
-- Nghiệp vụ: Tìm xem vận đơn đã đi qua những chuyến xe/chặng nào, tài xế nào lái, bưu cục nào.
-- ==============================================================================
SELECT 
    ma_theo_doi,
    loai_chang,
    trang_thai_chuyen_xe,
    diem_xuat_phat,
    diem_den,
    xe_van_chuyen,
    ten_tai_xe,
    thoi_gian_khoi_hanh,
    thoi_gian_den
FROM v_hanh_trinh_chi_tiet
WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'
ORDER BY thoi_gian_khoi_hanh ASC;


-- ==============================================================================
-- QUERY 4: Thống kê hiệu suất làm việc của Tài xế và Xe tải
-- Nghiệp vụ: Đếm số chặng xe hoàn thành, tổng thời gian lái thực tế để tính hiệu suất.
-- ==============================================================================
SELECT 
    t.ho_ten as ten_tai_xe,
    t.bang_lai,
    p.bien_so as xe_mac_dinh,
    COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen_da_xong,
    COUNT(CASE WHEN c.trang_thai = 'dang_di_chuyen' THEN 1 END) as so_chuyen_dang_chay,
    ROUND(SUM(EXTRACT(EPOCH FROM (c.thoi_gian_den - c.thoi_gian_khoi_hanh)) / 3600)::numeric, 1) as tong_so_gio_lai_thuc_te
FROM tai_xe t
LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien
LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe
GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so
ORDER BY so_chuyen_da_xong DESC;


-- ==============================================================================
-- QUERY 5: Báo cáo sự cố phát sinh kèm thông tin truy cứu trách nhiệm
-- Nghiệp vụ: Liệt kê sự cố và tìm xe/tài xế chịu trách nhiệm tương ứng trong chặng xảy ra sự cố.
-- ==============================================================================
SELECT 
    s.ma_su_co,
    v.ma_theo_doi as ma_van_don,
    kh.ho_ten as ten_khach_hang,
    s.loai_su_co,
    s.muc_do as muc_do_nghiem_trong,
    s.trang_thai as trang_thai_xu_ly,
    s.mo_ta as mo_ta_su_co,
    COALESCE(c.loai_chang::text, 'Sự cố tại Kho bãi') as giai_doan_xay_ra,
    t.ho_ten as tai_xe_van_hanh,
    p.bien_so as xe_van_hanh
FROM su_co s
JOIN van_don v ON s.ma_van_don = v.ma_van_don
JOIN khach_hang kh ON v.ma_khach_hang = kh.ma_khach_hang
LEFT JOIN chang_van_chuyen c ON s.ma_chang = c.ma_chang
LEFT JOIN tai_xe t ON c.ma_tai_xe = t.ma_tai_xe
LEFT JOIN phuong_tien p ON c.ma_phuong_tien = p.ma_phuong_tien
ORDER BY s.muc_do DESC, s.thoi_gian_bao_cao DESC;


-- ==============================================================================
-- PHẦN III: KỊCH BẢN KIỂM THỬ TỰ ĐỘNG HÓA NGHIỆP VỤ (CORRECTNESS TEST-CASES)
-- ==============================================================================

-- 1. Thử nghiệm Trigger 1 & 3: Tự động tính cước, sinh hóa đơn và hành trình khi tạo Vận đơn mới
-- Chúng ta chèn một vận đơn mới (kích thước: 30x20x15 cm, nặng 2kg, loại dịch vụ Nhanh).
INSERT INTO van_don (ma_theo_doi, ma_khach_hang, dia_chi_gui, dia_chi_nhan, ma_loai_dich_vu, trang_thai, trong_luong_kg, chieu_dai_cm, chieu_rong_cm, chieu_cao_cm, gia_tri_khai_bao, sdt_nguoi_nhan, so_kien)
VALUES (
    'VĐ-TEST-TRIGGER-001',
    (SELECT ma_khach_hang FROM khach_hang LIMIT 1),
    '123 Đường Láng, Hà Nội',
    '789 Nguyễn Huệ, TP. HCM',
    (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'),
    'cho_xu_ly',
    2.00, 30.0, 20.0, 15.0,
    1000000.00,
    '0900000001',
    1
);

-- => KIỂM TRA: Hóa đơn có được tự động tính tiền và chèn vào bảng hoa_don không?
SELECT * FROM hoa_don WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001');

-- => KIỂM TRA: Sự kiện theo dõi timeline có tự động chèn trạng thái 'da_tiep_nhan' không?
SELECT * FROM su_kien_theo_doi WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001');


-- 2. Thử nghiệm Trigger 2 & 3: Tự động ghi nhận ngay_giao_thuc_te và sự kiện timeline khi cập nhật 'da_giao'
UPDATE van_don 
SET trang_thai = 'da_giao' 
WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001';

-- => KIỂM TRA: Cột ngay_giao_thuc_te của đơn hàng có tự động cập nhật mốc thời gian NOW() không?
SELECT ma_theo_doi, trang_thai, ngay_giao_thuc_te FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001';

-- => KIỂM TRA: Có tự động sinh ra sự kiện timeline trạng thái 'da_giao' tại địa chỉ nhận không?
SELECT * FROM su_kien_theo_doi WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001') ORDER BY thoi_gian_su_kien ASC;


-- ==============================================================================
-- PHẦN IV: ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN VỚI CHỈ MỤC INDEX (PERFORMANCE EVALUATION)
-- Nghiệp vụ: Chạy giải thích chi tiết kế hoạch thực thi để chứng minh hiệu năng tối ưu
-- ==============================================================================

-- 1. Đánh giá hiệu năng truy vết hành trình đơn hàng (Query 3)
-- (Phép toán JOIN qua bảng trung gian chi_tiet_chang nhiều dòng sẽ được tối ưu nhờ Indexes)
EXPLAIN ANALYZE
SELECT * FROM v_hanh_trinh_chi_tiet WHERE ma_theo_doi = 'VĐ-HN-HCMC-001';

-- 2. Đánh giá hiệu năng báo cáo sự cố (Query 5)
EXPLAIN ANALYZE
SELECT 
    s.ma_su_co, v.ma_theo_doi, kh.ho_ten, s.loai_su_co, s.muc_do
FROM su_co s
JOIN van_don v ON s.ma_van_don = v.ma_van_don
JOIN khach_hang kh ON v.ma_khach_hang = kh.ma_khach_hang
WHERE s.muc_do = 'cao';
