-- ==============================================================================
-- FILE: Queries.sql
-- MỤC ĐÍCH: Demo các câu lệnh truy vấn (Queries) nghiệp vụ thực tế trên DB Logistics
-- HƯỚNG DẪN: Chạy các câu lệnh này sau khi đã đổ dữ liệu bằng InsertData.sql
-- ==============================================================================

-- ==============================================================================
-- QUERY 1: Tra cứu hành trình chi tiết (Timeline) của một đơn hàng cụ thể
-- Nghiệp vụ: Khách hàng nhập mã vận đơn để theo dõi hàng đang ở đâu, đã qua những bưu cục nào.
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
-- QUERY 2: Báo cáo tài chính & Đối soát công nợ theo từng Khách hàng
-- Nghiệp vụ: Tính tổng doanh thu, tiền thuế, tổng thanh toán và thống kê số hóa đơn 
-- đã trả, chưa trả, quá hạn của từng khách hàng để làm đối soát cuối tháng.
-- ==============================================================================
SELECT 
    k.ho_ten,
    k.ten_cong_ty,
    k.loai_khach_hang,
    COUNT(h.ma_hoa_don) as tong_so_hoa_don,
    SUM(h.tong_truoc_thue) as tong_doanh_thu_chua_thue,
    SUM(h.thue) as tong_thue_vat,
    SUM(h.tong_tien) as tong_doanh_thu_da_thue,
    COUNT(CASE WHEN h.trang_thai = 'da_thanh_toan' THEN 1 END) as so_hoa_don_da_tra,
    COUNT(CASE WHEN h.trang_thai = 'chua_thanh_toan' THEN 1 END) as so_hoa_don_chua_tra,
    COUNT(CASE WHEN h.trang_thai = 'qua_han' THEN 1 END) as so_hoa_don_qua_han
FROM khach_hang k
LEFT JOIN hoa_don h ON k.ma_khach_hang = h.ma_khach_hang
GROUP BY k.ma_khach_hang, k.ho_ten, k.ten_cong_ty, k.loai_khach_hang
ORDER BY tong_doanh_thu_da_thue DESC NULLS LAST;


-- ==============================================================================
-- QUERY 3: Truy vết hành trình các chặng vận chuyển thực tế của một kiện hàng (Gom hàng)
-- Nghiệp vụ: Tìm xem vận đơn đã đi qua những chuyến xe nào, do tài xế nào lái, 
-- xe biển số mấy, xuất phát từ kho nào đến kho nào.
-- (Bao phủ mối quan hệ Nhiều-Nhiều giải quyết qua bảng chi_tiet_chang)
-- ==============================================================================
SELECT 
    v.ma_theo_doi,
    c.loai_chang,
    c.trang_thai as trang_thai_chuyen_xe,
    COALESCE(k_di.ten_kho, 'Nhà người gửi (First Mile)') as diem_xuat_phat,
    COALESCE(k_den.ten_kho, 'Địa chỉ người nhận (Last Mile)') as diem_den,
    p.bien_so as xe_van_chuyen,
    t.ho_ten as ten_tai_xe,
    ct.trang_thai_quet_ma,
    c.thoi_gian_khoi_hanh,
    c.thoi_gian_den
FROM van_don v
JOIN chi_tiet_chang ct ON v.ma_van_don = ct.ma_van_don
JOIN chang_van_chuyen c ON ct.ma_chang = c.ma_chang
LEFT JOIN kho k_di ON c.ma_kho_xuat_phat = k_di.ma_kho
LEFT JOIN kho k_den ON c.ma_kho_dich = k_den.ma_kho
LEFT JOIN phuong_tien p ON c.ma_phuong_tien = p.ma_phuong_tien
LEFT JOIN tai_xe t ON c.ma_tai_xe = t.ma_tai_xe
WHERE v.ma_theo_doi = 'VĐ-HN-HCMC-001'
ORDER BY c.thoi_gian_khoi_hanh ASC;


-- ==============================================================================
-- QUERY 4: Thống kê hiệu suất làm việc của Tài xế và Xe tải
-- Nghiệp vụ: Đếm số chặng xe tài xế đã hoàn thành, chặng xe đang chạy và tổng thời gian 
-- chạy thực tế của các chặng đã xong để tính lương thưởng hiệu suất.
-- ==============================================================================
SELECT 
    t.ho_ten as ten_tai_xe,
    t.bang_lai,
    p.bien_so as xe_mac_dinh,
    COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen_da_xong,
    COUNT(CASE WHEN c.trang_thai = 'dang_di_chuyen' THEN 1 END) as so_chuyen_dang_chay,
    -- Tính tổng số giờ chạy của các chuyến đã hoàn thành
    ROUND(SUM(EXTRACT(EPOCH FROM (c.thoi_gian_den - c.thoi_gian_khoi_hanh)) / 3600)::numeric, 1) as tong_so_gio_lai_thuc_te
FROM tai_xe t
LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien
LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe
GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so
ORDER BY so_chuyen_da_xong DESC;


-- ==============================================================================
-- QUERY 5: Báo cáo sự cố phát sinh kèm thông tin truy cứu trách nhiệm
-- Nghiệp vụ: Liệt kê các kiện hàng gặp sự cố, loại sự cố, chi tiết sự cố, 
-- và tìm thông tin xe/tài xế chịu trách nhiệm chính tại thời điểm xảy ra sự cố.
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
