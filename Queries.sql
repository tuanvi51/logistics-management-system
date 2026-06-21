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
JOIN su_kien_theo_doi s ON v.ma_van_don = s.ma_van_don -- Phép liên kết nội (INNER JOIN) biểu diễn mối quan hệ 1-N
WHERE v.ma_theo_doi = 'VĐ-HN-DN-003'                  -- Lọc theo mã theo dõi duy nhất
ORDER BY s.thoi_gian_su_kien ASC;                     -- Đảm bảo trình tự thời gian tuyến tính tăng dần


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
ORDER BY tong_doanh_thu_da_thue DESC; -- Định vị các đối tác mang lại giá trị thương mại lớn nhất lên hàng đầu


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
WHERE ma_theo_doi = 'VĐ-HN-DN-003'
ORDER BY thoi_gian_khoi_hanh ASC; -- Sắp xếp lộ trình di chuyển theo trình tự các chặng kế tiếp nhau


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
-- QUERY 6: Thống kê đơn hàng giao trễ hạn và chuẩn hóa thông tin người nhận
-- Nghiệp vụ: Lọc các đơn hàng đã giao (da_giao) nhưng ngày giao thực tế muộn hơn ngày giao dự kiến. 
-- Sử dụng các hàm xử lý chuỗi để chuẩn hóa thông tin hiển thị người nhận (viết hoa, định dạng số điện thoại ẩn các số cuối)
-- và tính toán chính xác khoảng thời gian trễ bằng các hàm Date/Time.
-- ==============================================================================
SELECT 
    v.ma_theo_doi,
    UPPER(TRIM(v.dia_chi_nhan)) AS dia_chi_nhan_chuan_hoa,
    -- Che giấu 3 số cuối của số điện thoại người nhận để bảo mật thông tin
    CONCAT(SUBSTRING(v.sdt_nguoi_nhan FROM 1 FOR LENGTH(v.sdt_nguoi_nhan) - 3), '***') AS sdt_nguoi_nhan_bao_mat,
    v.ngay_giao_du_kien,
    v.ngay_giao_thuc_te,
    -- Tính số ngày và giờ giao trễ
    AGE(v.ngay_giao_thuc_te, v.ngay_giao_du_kien) AS thoi_gian_tre,
    -- Trích xuất số ngày trễ cụ thể dưới dạng số thực
    ROUND((EXTRACT(EPOCH FROM (v.ngay_giao_thuc_te - v.ngay_giao_du_kien)) / 86400)::numeric, 1) AS so_ngay_tre
FROM van_don v
WHERE v.trang_thai = 'da_giao'
  AND v.ngay_giao_thuc_te > v.ngay_giao_du_kien
ORDER BY so_ngay_tre DESC;


-- ==============================================================================
-- QUERY 7: Tìm kiếm các khách hàng doanh nghiệp có tổng tiền hóa đơn lớn hơn mức trung bình chung
-- Nghiệp vụ: Phòng kế toán cần lập danh sách các tài khoản doanh nghiệp lớn (VIP) có tổng doanh thu đóng góp vượt trội.
-- Sử dụng truy vấn con (nested query) lồng trong điều kiện HAVING kết hợp GROUP BY để lọc kết quả.
-- ==============================================================================
SELECT 
    k.ma_khach_hang,
    k.ho_ten,
    k.ten_cong_ty,
    COUNT(h.ma_hoa_don) AS so_hoa_don_da_phat_hanh,
    SUM(h.tong_tien) AS tong_tien_hoa_don,
    ROUND(AVG(h.tong_tien)::numeric, 2) AS gia_tri_hoa_don_trung_binh
FROM khach_hang k
JOIN hoa_don h ON k.ma_khach_hang = h.ma_khach_hang
WHERE k.loai_khach_hang = 'doanh_nghiep'
GROUP BY k.ma_khach_hang, k.ho_ten, k.ten_cong_ty
HAVING SUM(h.tong_tien) > (
    -- Truy vấn con: Tính tổng chi tiêu trung bình của một khách hàng doanh nghiệp
    SELECT AVG(tong_chi_tieu_dn)
    FROM (
        SELECT SUM(h2.tong_tien) AS tong_chi_tieu_dn
        FROM khach_hang k2
        JOIN hoa_don h2 ON k2.ma_khach_hang = h2.ma_khach_hang
        WHERE k2.loai_khach_hang = 'doanh_nghiep'
        GROUP BY k2.ma_khach_hang
    ) sub
)
ORDER BY tong_tien_hoa_don DESC;


-- ==============================================================================
-- KỊCH BẢN KIỂM THỬ TỰ ĐỘNG HÓA NGHIỆP VỤ (CORRECTNESS TEST-CASES)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- KỊCH BẢN 1: Kiểm thử Trigger t_tu_dong_tao_hoa_don & t_tu_dong_ghi_su_kien
-- Mục tiêu: Xác thực khả năng tự động tính cước phí bưu gửi bằng cách quy đổi thể tích theo IATA,
--           tự động khởi tạo hóa đơn chưa thanh toán trong vòng 7 ngày, và tự động ghi nhận
--           sự kiện khởi tạo hành trình 'da_tiep_nhan' khi thêm mới bản ghi vận đơn.
-- ------------------------------------------------------------------------------
-- 1a. Vận đơn 1 kiện (so_kien = 1)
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

-- 1b. Vận đơn 3 kiện (so_kien = 3) để thử nghiệm tính thêm phụ phí kiện hàng vượt trội
INSERT INTO van_don (ma_theo_doi, ma_khach_hang, dia_chi_gui, dia_chi_nhan, ma_loai_dich_vu, trang_thai, trong_luong_kg, chieu_dai_cm, chieu_rong_cm, chieu_cao_cm, gia_tri_khai_bao, sdt_nguoi_nhan, so_kien)
VALUES (
    'VĐ-TEST-TRIGGER-002',
    (SELECT ma_khach_hang FROM khach_hang LIMIT 1),
    '123 Đường Láng, Hà Nội',
    '789 Nguyễn Huệ, TP. HCM',
    (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'),
    'cho_xu_ly',
    2.00, 30.0, 20.0, 15.0,
    1000000.00,
    '0900000001',
    3
);

-- => KIỂM TRA 1.1: Hóa đơn tài chính liên đới tự động khởi tạo trong bảng hoa_don
-- (VĐ-TEST-TRIGGER-001 không có phụ cước, VĐ-TEST-TRIGGER-002 có thêm 10,000đ phụ phí cho 2 kiện vượt thêm)
SELECT v.ma_theo_doi, v.so_kien, h.tong_truoc_thue, h.thue, h.tong_tien, h.trang_thai
FROM hoa_don h
JOIN van_don v ON h.ma_van_don = v.ma_van_don
WHERE v.ma_theo_doi IN ('VĐ-TEST-TRIGGER-001', 'VĐ-TEST-TRIGGER-002');

-- => KIỂM TRA 1.2: Bản ghi dòng thời gian đầu tiên tự động ghi nhận trong bảng su_kien_theo_doi
SELECT s.ma_su_kien, v.ma_theo_doi, s.trang_thai, s.mo_ta_vi_tri, s.ghi_chu
FROM su_kien_theo_doi s
JOIN van_don v ON s.ma_van_don = v.ma_van_don
WHERE v.ma_theo_doi IN ('VĐ-TEST-TRIGGER-001', 'VĐ-TEST-TRIGGER-002');


-- ------------------------------------------------------------------------------
-- KỊCH BẢN 2: Kiểm thử Trigger t_cap_nhat_ngay_giao & t_tu_dong_ghi_su_kien khi hoàn tất giao hàng
-- Mục tiêu: Xác thực khi cập nhật trạng thái vận đơn sang 'da_giao', trigger BEFORE UPDATE sẽ
--           tự động ghi nhận mốc thời gian giao hàng thực tế bằng mốc thời gian hệ thống và
--           trigger AFTER UPDATE sẽ tự động sinh thêm sự kiện timeline hành trình với mô tả địa điểm nhận hàng.
-- ------------------------------------------------------------------------------
UPDATE van_don 
SET trang_thai = 'da_giao' 
WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001';

-- => KIỂM TRA 2.1: Mốc thời gian giao hàng thực tế (ngay_giao_thuc_te) tự động ghi nhận
SELECT ma_theo_doi, trang_thai, ngay_giao_thuc_te FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001';

-- => KIỂM TRA 2.2: Dòng lịch sử sự kiện mới tự động chèn vào timeline với trạng thái 'da_giao'
SELECT * FROM su_kien_theo_doi WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001') ORDER BY thoi_gian_su_kien ASC;


-- ------------------------------------------------------------------------------
-- KỊCH BẢN 3: Kiểm thử thủ tục lưu trữ sp_cap_nhat_vi_tri_xe
-- Mục tiêu: Xác thực khả năng cập nhật định vị GPS phương tiện và tự động đồng bộ hành trình
--           dưới dạng sự kiện 'dang_trung_chuyen' cho mọi vận đơn hiện đang được xếp trên phương tiện đó.
-- Lưu ý kỹ thuật: Do PostgreSQL không hỗ trợ truyền biểu thức lồng vào lệnh CALL trực tiếp,
--                 ta thực hiện bao bọc thủ tục bằng khối mã lệnh DO $$ ... $$ dùng biến tạm.
-- ------------------------------------------------------------------------------
DO $$
DECLARE
    v_xe_id UUID;
BEGIN
    SELECT ma_phuong_tien INTO v_xe_id FROM phuong_tien WHERE bien_so = '51D-987.65';
    CALL sp_cap_nhat_vi_tri_xe(v_xe_id, 18.4556::double precision, 105.7025::double precision, 'Ngã ba Đồng Lộc, Hà Tĩnh');
END $$;

-- => KIỂM TRA 3.1: Kiểm tra cập nhật tọa độ thành công trên xe tải mục tiêu
SELECT bien_so, vi_do_hien_tai, kinh_do_hien_tai, lan_cap_nhat_cuoi 
FROM phuong_tien WHERE bien_so = '51D-987.65';

-- => KIỂM TRA 3.2: Kiểm tra các vận đơn xếp trên chuyến xe tải này đã tự động cập nhật timeline GPS
SELECT s.ma_van_don, v.ma_theo_doi, s.trang_thai, s.vi_do, s.kinh_do, s.mo_ta_vi_tri, s.thoi_gian_su_kien
FROM su_kien_theo_doi s
JOIN van_don v ON s.ma_van_don = v.ma_van_don
WHERE v.ma_theo_doi = 'VĐ-HN-HCMC-001'
ORDER BY s.thoi_gian_su_kien DESC;


-- ==============================================================================
-- ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN VỚI CHỈ MỤC INDEX (PERFORMANCE EVALUATION)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. Đánh giá hiệu năng truy vết hành trình đơn hàng chi tiết (Truy vấn VIEW v_hanh_trinh_chi_tiet)
-- Giải thích kỹ thuật: Lệnh EXPLAIN ANALYZE được thực thi nhằm phân tích cây kế hoạch thực thi (Query Execution Plan)
--                      của PostgreSQL. Kết quả sẽ biểu diễn thời gian thực thi thực tế (Execution Time)
--                      và chứng minh chỉ mục idx_chi_tiet_chang_van_don được tối ưu hóa để loại bỏ Seq Scan.
-- ------------------------------------------------------------------------------
EXPLAIN ANALYZE
SELECT * FROM v_hanh_trinh_chi_tiet WHERE ma_theo_doi = 'VĐ-HN-DN-003';

-- ------------------------------------------------------------------------------
-- 2. Đánh giá hiệu năng truy vấn báo cáo sự cố nghiêm trọng (Truy vấn 5 lọc theo muc_do)
-- Giải thích kỹ thuật: Phân tích hiệu năng quét chỉ mục lọc điều kiện trên tập dữ liệu sự cố.
-- ------------------------------------------------------------------------------
EXPLAIN ANALYZE
SELECT 
    s.ma_su_co, v.ma_theo_doi, kh.ho_ten, s.loai_su_co, s.muc_do
FROM su_co s
JOIN van_don v ON s.ma_van_don = v.ma_van_don
JOIN khach_hang kh ON v.ma_khach_hang = kh.ma_khach_hang
WHERE s.muc_do = 'cao';
