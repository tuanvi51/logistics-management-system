-- ==============================================================================
-- FILE: Queries.sql
-- PHÂN HỆ: TRUY VẤN NGHIỆP VỤ & KIỂM THỬ KHẢ NĂNG HOẠT ĐỘNG HỆ THỐNG
-- MỤC ĐÍCH: Demo các câu lệnh truy vấn dữ liệu nghiệp vụ, các kịch bản kiểm th
-- ==============================================================================
-- TRUY VẤN NGHIỆP VỤ CỐT LÕI (CORE QUERIES)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- TRUY VẤN 1: Tra cứu tiến trình sự kiện (Timeline) của một vận đơn cụ thể
-- Ý nghĩa nghiệp vụ: Cho phép khách hàng hoặc nhân viên đối soát tra cứu toàn bộ
--                   lịch sử trạng thái và dòng thời gian xử lý của bưu gửi.
-- Phân tích tối ưu: Việc sử dụng mệnh đề WHERE lọc theo trường ma_theo_doi (có ràng buộc
--                   UNIQUE) giúp PostgreSQL thực hiện tìm kiếm bằng cơ chế quét chỉ mục (Index Scan)
--                   tức thời thay vì quét toàn bộ bảng vật lý (Sequential Scan).
-- ------------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------------
-- TRUY VẤN 2: Báo cáo tài chính tổng hợp và đối soát công nợ theo khách hàng
-- Ý nghĩa nghiệp vụ: Cung cấp thông tin tổng hợp về doanh thu, thuế phát sinh, doanh thu sau thuế
--                   và phân rã trạng thái thanh toán hóa đơn của từng khách hàng.
-- Phân tích tối ưu: Sử dụng khung nhìn v_bao_cao_doanh_thu_khach_hang đã được định nghĩa sẵn,
--                   giúp đóng gói và che giấu các phép kết nối (JOIN) phức tạp cùng thuật toán gom nhóm (GROUP BY).
-- ------------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------------
-- TRUY VẤN 3: Truy vết chi tiết các chặng vận chuyển vật lý của vận đơn
-- Ý nghĩa nghiệp vụ: Phục vụ công tác quản trị chuỗi cung ứng, theo dõi lộ trình bốc xếp
--                   đơn hàng qua các phương tiện vận tải và nhân sự tài xế chịu trách nhiệm.
-- Phân tích tối ưu: Truy xuất thông qua khung nhìn v_hanh_trinh_chi_tiet, thực hiện kết hợp
--                   quan hệ Nhiều-Nhiều (N:M) giữa bảng vận đơn và bảng chặng thông qua bảng trung gian chi_tiet_chang.
-- ------------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------------
-- TRUY VẤN 4: Thống kê hiệu suất vận hành của Xe tải và Tài xế
-- Ý nghĩa nghiệp vụ: Đánh giá tần suất làm việc của tài xế và thời gian thực chạy trên đường
--                   để tính toán lương và hiệu năng khai thác tài sản phương tiện.
-- Lưu ý lập trình: 
--   - Sử dụng hàm tổng hợp có điều kiện COUNT(CASE WHEN...) để đếm số chuyến xe theo trạng thái.
--   - Sử dụng hàm trích xuất EXTRACT(EPOCH FROM...) để đo lường khoảng cách thời gian và quy đổi ra giờ lái thực tế.
--   - Áp dụng phép liên kết ngoài LEFT JOIN nhằm bảo toàn dữ liệu cho những tài xế mới nhận việc chưa thực hiện chuyến xe nào.
-- ------------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------------
-- TRUY VẤN 5: Thống kê và phân nhóm sự cố vận hành cùng trách nhiệm liên đới
-- Ý nghĩa nghiệp vụ: Báo cáo chất lượng vận hành phục vụ quản trị rủi ro bưu chính, xác định
--                   phương tiện và tài xế chịu trách nhiệm tại thời điểm xảy ra sự cố trên hành trình.
-- Lưu ý lập trình: 
--   - Sử dụng hàm COALESCE để hiển thị 'Sự cố tại Kho bãi' đối với các sự cố không phát sinh trên chặng di chuyển.
--   - Sử dụng LEFT JOIN để giữ lại toàn bộ sự cố bao gồm cả sự cố xảy ra ngoài phạm vi vận chuyển của xe.
-- ------------------------------------------------------------------------------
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


-- ------------------------------------------------------------------------------
-- TRUY VẤN 6: Báo cáo vận đơn giao trễ hạn và định dạng chuẩn hóa thông tin người nhận
-- Ý nghĩa nghiệp vụ: Xác định chất lượng dịch vụ vận chuyển thông qua chỉ số cam kết thời gian (SLA).
--                   Đồng thời thực hiện các biện pháp kỹ thuật che dấu dữ liệu nhạy cảm (Data Masking) để bảo mật thông tin.
-- Lưu ý lập trình:
--   - Sử dụng hàm UPPER và TRIM để chuẩn hóa địa chỉ.
--   - Sử dụng hàm SUBSTRING và CONCAT để che dấu 3 chữ số cuối của số điện thoại người nhận.
--   - Sử dụng hàm AGE và phép tính thời gian thực hiện đo lường số ngày trễ hạn.
-- ------------------------------------------------------------------------------
SELECT 
    v.ma_theo_doi,
    UPPER(TRIM(v.dia_chi_nhan)) AS dia_chi_nhan_chuan_hoa,
    CONCAT(SUBSTRING(v.sdt_nguoi_nhan FROM 1 FOR LENGTH(v.sdt_nguoi_nhan) - 3), '***') AS sdt_nguoi_nhan_bao_mat,
    v.ngay_giao_du_kien,
    v.ngay_giao_thuc_te,
    AGE(v.ngay_giao_thuc_te, v.ngay_giao_du_kien) AS thoi_gian_tre,
    ROUND((EXTRACT(EPOCH FROM (v.ngay_giao_thuc_te - v.ngay_giao_du_kien)) / 86400)::numeric, 1) AS so_ngay_tre
FROM van_don v
WHERE v.trang_thai = 'da_giao'
  AND v.ngay_giao_thuc_te > v.ngay_giao_du_kien
ORDER BY so_ngay_tre DESC;


-- ------------------------------------------------------------------------------
-- TRUY VẤN 7: Phân tích danh sách khách hàng doanh nghiệp có doanh số vượt ngưỡng trung bình chung
-- Ý nghĩa nghiệp vụ: Xác định nhóm khách hàng doanh nghiệp thuộc nhóm VIP mang lại nguồn doanh thu đóng góp lớn.
-- Lưu ý lập trình:
--   - Áp dụng mệnh đề HAVING để thực hiện bộ lọc trên dữ liệu sau khi đã gom nhóm.
--   - Áp dụng truy vấn con lồng nhau 2 cấp (Subquery) trong mệnh đề HAVING để tính toán động giá trị doanh số trung bình chung.
-- ------------------------------------------------------------------------------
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

-- => KIỂM TRA 1.1: Hóa đơn tài chính liên đới tự động khởi tạo trong bảng hoa_don
SELECT * FROM hoa_don WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001');

-- => KIỂM TRA 1.2: Bản ghi dòng thời gian đầu tiên tự động ghi nhận trong bảng su_kien_theo_doi
SELECT * FROM su_kien_theo_doi WHERE ma_van_don = (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-TEST-TRIGGER-001');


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
