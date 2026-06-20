-- ==============================================================================
-- FILE: InsertData.sql
-- MỤC ĐÍCH: Khởi tạo dữ liệu mẫu bao phủ 100% tất cả các trường hợp (Full Coverage Mock Data)
-- HƯỚNG DẪN: Chạy file này sau khi đã chạy thành công CreateTable.sql
-- ==============================================================================

-- 1. LÀM SẠCH DATABASE TRƯỚC KHI CHÈN MỚI
ALTER TABLE van_don DISABLE TRIGGER ALL;

TRUNCATE TABLE chi_tiet_chang CASCADE;
TRUNCATE TABLE hoa_don CASCADE;
TRUNCATE TABLE su_co CASCADE;
TRUNCATE TABLE su_kien_theo_doi CASCADE;
TRUNCATE TABLE chang_van_chuyen CASCADE;
TRUNCATE TABLE van_don CASCADE;
TRUNCATE TABLE kho CASCADE;
TRUNCATE TABLE tai_xe CASCADE;
TRUNCATE TABLE phuong_tien CASCADE;
TRUNCATE TABLE loai_dich_vu CASCADE;
TRUNCATE TABLE khach_hang CASCADE;

-- ==========================================
-- 2. CHÈN BẢNG KHÁCH HÀNG (20 khách hàng)
-- Bao phủ kiểu phân loại: dm_loai_khach_hang ('ca_nhan', 'doanh_nghiep')
-- ==========================================
INSERT INTO khach_hang (ho_ten, email, so_dien_thoai, ten_cong_ty, loai_khach_hang, duong, thanh_pho, tinh, ma_buu_chinh, quoc_gia, vi_do, kinh_do) VALUES
('Nguyễn Văn An', 'an.nguyen@email.com', '0901234567', NULL, 'ca_nhan', '123 Đường Láng', 'Hà Nội', 'Hà Nội', '100000', 'Việt Nam', 21.01234, 105.81234),
('Trần Thị Bình', 'binh.tran@email.com', '0912345678', NULL, 'ca_nhan', '789 Nguyễn Huệ', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.7769, 106.7009),
('Lê Hoàng Nam', 'nam.le@email.com', '0988888888', NULL, 'ca_nhan', '15 Trần Hưng Đạo', 'Đà Nẵng', 'Đà Nẵng', '550000', 'Việt Nam', 16.0678, 108.2234),
('Phạm Minh Đức', 'duc.pham@email.com', '0977654321', NULL, 'ca_nhan', '99 Mậu Thân', 'Cần Thơ', 'Cần Thơ', '900000', 'Việt Nam', 10.0371, 105.7882),
('Vũ Quốc Việt', 'viet.vu@email.com', '0967654321', NULL, 'ca_nhan', '45 Lạch Tray', 'Hải Phòng', 'Hải Phòng', '180000', 'Việt Nam', 20.8449, 106.6881),
('Công ty TNHH Minh Long', 'contact@minhlong.com', '0243987654', 'Minh Long Logistics Ltd.', 'doanh_nghiep', '456 Lê Duẩn', 'Đà Nẵng', 'Đà Nẵng', '550000', 'Việt Nam', 16.0680, 108.2240),
('Tập đoàn Hoa Sen', 'info@hoasen.vn', '0283999999', 'Hoa Sen Group', 'doanh_nghiep', '183 Nguyễn Văn Trỗi', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.7915, 106.6789),
('Tổng công ty Thần Tốc', 'admin@thantoc.vn', '0243111222', 'Thần Tốc Group JSC', 'doanh_nghiep', '12 Phạm Hùng', 'Hà Nội', 'Hà Nội', '100000', 'Việt Nam', 21.0165, 105.7821),
('Bùi Thị Mai', 'mai.bui@email.com', '0944555666', NULL, 'ca_nhan', '12 Trần Phú', 'Nha Trang', 'Khánh Hòa', '650000', 'Việt Nam', 12.2388, 109.1963),
('Đặng Anh Tuấn', 'tuan.dang@email.com', '0933221144', NULL, 'ca_nhan', '88 Đồng Khởi', 'Biên Hòa', 'Đồng Nai', '810000', 'Việt Nam', 10.9574, 106.8426),
('Đỗ Hoàng Long', 'long.do@email.com', '0922334455', NULL, 'ca_nhan', '50 Lạch Tray', 'Hải Phòng', 'Hải Phòng', '180000', 'Việt Nam', 20.8500, 106.6800),
('Công ty TNHH Vận Tải Đông Á', 'contact@donga.vn', '02363777888', 'Đông Á Logistics', 'doanh_nghiep', '12 Hàm Nghi', 'Đà Nẵng', 'Đà Nẵng', '550000', 'Việt Nam', 16.0600, 108.2100),
('Vương Quốc Bình', 'binh.vuong@email.com', '0933445566', NULL, 'ca_nhan', '45 Trần Phú', 'Nha Trang', 'Khánh Hòa', '650000', 'Việt Nam', 12.2400, 109.1900),
('Công ty CP Sữa Việt Nam (Vinamilk)', 'logistic.team@vinamilk.com.vn', '02854155555', 'Vinamilk', 'doanh_nghiep', '10 Tân Trào', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.7289, 106.7214),
('Nguyễn Thị Chi', 'chi.nguyen@email.com', '0944556677', NULL, 'ca_nhan', '222 Lê Lợi', 'Vinh', 'Nghệ An', '430000', 'Việt Nam', 18.6734, 105.6812),
('Lý Gia Thành', 'thanh.ly@email.com', '0955667788', NULL, 'ca_nhan', '77 Quang Trung', 'Cần Thơ', 'Cần Thơ', '900000', 'Việt Nam', 10.0200, 105.7700),
('Công ty TNHH Dệt May Phong Phú', 'shipment@phongphu.com', '02838960124', 'Phong Phu Corp', 'doanh_nghiep', '48 Tăng Nhơn Phú', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.8300, 106.7800),
('Hà Minh Tuấn', 'tuan.ha@email.com', '0966778899', NULL, 'ca_nhan', '55 Hùng Vương', 'Huế', 'Thừa Thiên Huế', '530000', 'Việt Nam', 16.4637, 107.5908),
('Trịnh Công Sơn', 'son.trinh@email.com', '0977889900', NULL, 'ca_nhan', '9 Điện Biên Phủ', 'Hà Nội', 'Hà Nội', '100000', 'Việt Nam', 21.0300, 105.8400),
('Công ty CP Bán lẻ Kỹ thuật số FPT', 'import.fpt@fpt.com.vn', '02473006600', 'FPT Retail', 'doanh_nghiep', '261 Khánh Hội', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.7554, 106.7011);

-- ==========================================
-- 3. CHÈN BẢNG DỊCH VỤ (4 loại dịch vụ)
-- ==========================================
INSERT INTO loai_dich_vu (ten_loai, mo_ta, gia_co_ban, so_ngay_toi_thieu, so_ngay_toi_da, trang_thai_hoat_dong) VALUES
('Hỏa Tốc', 'Giao nhận siêu tốc trong vòng 24 giờ giữa các thành phố lớn', 50000.00, 1, 1, TRUE),
('Chuyển Phát Nhanh', 'Dịch vụ giao hàng tiêu chuẩn nhanh từ 1-3 ngày', 30000.00, 1, 3, TRUE),
('Tiết Kiệm', 'Giao hàng tiết kiệm bằng đường bộ từ 3-5 ngày', 15000.00, 3, 5, TRUE),
('Siêu Tiết Kiệm', 'Vận chuyển hàng lô/hàng nặng giá rẻ từ 5-7 ngày', 10000.00, 5, 7, TRUE);

-- ==========================================
-- 4. CHÈN BẢNG PHƯƠNG TIỆN (12 phương tiện)
-- Bao phủ phân loại: dm_loai_phuong_tien ('xe_tai', 'xe_may', 'container')
-- Bao phủ trạng thái: dm_trang_thai_phuong_tien ('san_sang', 'dang_su_dung', 'bao_tri')
-- ==========================================
INSERT INTO phuong_tien (loai_phuong_tien, bien_so, tai_trong_kg, the_tich_m3, trang_thai, vi_do_hien_tai, kinh_do_hien_tai, lan_cap_nhat_cuoi) VALUES
('xe_tai', '29C-123.45', 3500.00, 15.5, 'san_sang', 21.0285, 105.8542, CURRENT_TIMESTAMP),
('xe_tai', '51D-987.65', 5000.00, 22.0, 'dang_su_dung', 10.8230, 106.6290, CURRENT_TIMESTAMP),
('xe_may', '43A-555.55', 150.00, 0.5, 'san_sang', 16.0678, 108.2234, CURRENT_TIMESTAMP),
('xe_tai', '65C-111.22', 1500.00, 8.0, 'san_sang', 10.0371, 105.7882, CURRENT_TIMESTAMP),
('xe_tai', '15D-333.44', 2500.00, 12.0, 'san_sang', 20.8449, 106.6881, CURRENT_TIMESTAMP),
('container', '29R-007.89', 30000.00, 76.2, 'dang_su_dung', 20.9500, 106.2000, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
('container', '51R-012.34', 30000.00, 76.2, 'san_sang', 10.8000, 106.7000, CURRENT_TIMESTAMP - INTERVAL '1 hour'),
('xe_may', '29A-888.88', 120.00, 0.4, 'dang_su_dung', 21.0123, 105.8123, CURRENT_TIMESTAMP),
('xe_tai', '43C-666.66', 2000.00, 10.0, 'san_sang', 16.0600, 108.2100, CURRENT_TIMESTAMP),
('xe_tai', '15C-444.44', 3500.00, 16.0, 'san_sang', 20.8500, 106.6800, CURRENT_TIMESTAMP),
('xe_may', '65A-999.99', 120.00, 0.4, 'dang_su_dung', 10.0200, 105.7700, CURRENT_TIMESTAMP),
-- Phương tiện này phục vụ kịch bản bảo trì (bao_tri)
('xe_tai', '37C-888.88', 5000.00, 24.0, 'bao_tri', 18.6734, 105.6812, CURRENT_TIMESTAMP);

-- ==========================================
-- 5. CHÈN BẢNG TÀI XẾ (12 tài xế)
-- Bao phủ trạng thái: dm_trang_thai_tai_xe ('san_sang', 'dang_giao_hang', 'nghi_phep')
-- ==========================================
INSERT INTO tai_xe (ho_ten, so_dien_thoai, email, bang_lai, ma_phuong_tien, trang_thai) VALUES
('Lê Hoàng Nam', '0987654321', 'nam.le@logistics.com', 'GPLX-C-12345', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29C-123.45'), 'san_sang'),
('Phạm Minh Đức', '0977654321', 'duc.pham@logistics.com', 'GPLX-D-67890', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51D-987.65'), 'dang_giao_hang'),
('Vũ Quốc Việt', '0967654321', 'viet.vu@logistics.com', 'GPLX-A1-33221', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '43A-555.55'), 'san_sang'),
('Nguyễn Lâm Hoàng', '0907654321', 'hoang.nguyen@logistics.com', 'GPLX-FC-09876', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29R-007.89'), 'dang_giao_hang'),
('Trần Văn Hùng', '0917654321', 'hung.tran@logistics.com', 'GPLX-C-11111', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '65C-111.22'), 'san_sang'),
('Hoàng Văn Thắng', '0927654321', 'thang.hoang@logistics.com', 'GPLX-C-22222', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '15D-333.44'), 'san_sang'),
('Bùi Tiến Dũng', '0937654321', 'dung.bui@logistics.com', 'GPLX-FC-33333', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51R-012.34'), 'san_sang'),
('Ngô Văn Tài', '0947654321', 'tai.ngo@logistics.com', 'GPLX-A1-44444', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29A-888.88'), 'dang_giao_hang'),
('Nguyễn Hoàng Hải', '0951112222', 'hai.nguyen@logistics.com', 'GPLX-C-33333', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '43C-666.66'), 'san_sang'),
('Đặng Văn Khoa', '0952223333', 'khoa.dang@logistics.com', 'GPLX-C-44444', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '15C-444.44'), 'san_sang'),
('Lý Minh Triết', '0953334444', 'triet.ly@logistics.com', 'GPLX-A1-55555', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '65A-999.99'), 'dang_giao_hang'),
-- Tài xế nghỉ phép
('Trần Quốc Toản', '0954445555', 'toan.tran@logistics.com', 'GPLX-D-55555', (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '37C-888.88'), 'nghi_phep');

-- ==========================================
-- 6. CHÈN BẢNG KHO BÃI (8 kho)
-- Bao phủ phân loại: dm_loai_kho ('tong', 'trung_chuyen', 'dia_phuong')
-- Bao phủ trạng thái: dm_trang_thai_kho ('hoat_dong', 'tam_dung')
-- ==========================================
INSERT INTO kho (ten_kho, duong, thanh_pho, tinh, ma_buu_chinh, quoc_gia, vi_do, kinh_do, suc_chua, loai_kho, trang_thai) VALUES
('Kho Tổng Miền Bắc', '1 Đường Giải Phóng, Quận Hoàng Mai', 'Hà Nội', 'Hà Nội', '100000', 'Việt Nam', 21.0012, 105.8432, 10000, 'tong', 'hoat_dong'),
('Kho Trung Chuyển Miền Trung', '200 Điện Biên Phủ, Quận Thanh Khê', 'Đà Nẵng', 'Đà Nẵng', '550000', 'Việt Nam', 16.0654, 108.2109, 5000, 'trung_chuyen', 'hoat_dong'),
('Kho Tổng Miền Nam', '500 Xa Lộ Hà Nội, TP. Thủ Đức', 'TP. Hồ Chí Minh', 'TP. Hồ Chí Minh', '700000', 'Việt Nam', 10.8412, 106.7782, 12000, 'tong', 'hoat_dong'),
('Kho Khu Vực Cửu Long', '88 Đường Cách Mạng Tháng Tám, Quận Bình Thủy', 'Cần Thơ', 'Cần Thơ', '900000', 'Việt Nam', 10.0510, 105.7680, 4000, 'dia_phuong', 'hoat_dong'),
('Kho Cảng Hải Phòng', '12 Đường Lê Thánh Tông, Quận Ngô Quyền', 'Hải Phòng', 'Hải Phòng', '180000', 'Việt Nam', 20.8640, 106.7020, 6000, 'trung_chuyen', 'hoat_dong'),
('Kho Khu Vực Duyên Hải', '45 Bạch Đằng, Quận Hồng Bàng', 'Hải Phòng', 'Hải Phòng', '180000', 'Việt Nam', 20.8650, 106.6900, 3500, 'dia_phuong', 'hoat_dong'),
('Kho Phân Phối Bắc Trung Bộ', '12 Lê Lợi, Thành phố Vinh', 'Vinh', 'Nghệ An', '430000', 'Việt Nam', 18.6730, 105.6800, 3000, 'trung_chuyen', 'hoat_dong'),
-- Kho này phục vụ kịch bản tạm dừng hoạt động (tam_dung)
('Kho Khu Vực Nam Trung Bộ', '50 Hùng Vương, Nha Trang', 'Nha Trang', 'Khánh Hòa', '650000', 'Việt Nam', 12.2350, 109.1950, 4000, 'dia_phuong', 'tam_dung');

-- ==========================================
-- 7. CHÈN BẢNG VẬN ĐƠN (30 vận đơn)
-- Bao phủ trạng thái: dm_trang_thai_van_don ('cho_xu_ly', 'dang_van_chuyen', 'da_giao', 'that_lac', 'hoan_hang')
-- ==========================================
INSERT INTO van_don (ma_theo_doi, ma_khach_hang, dia_chi_gui, dia_chi_nhan, ma_loai_dich_vu, trang_thai, trong_luong_kg, chieu_dai_cm, chieu_rong_cm, chieu_cao_cm, gia_tri_khai_bao, chi_dan_dac_biet, sdt_nguoi_nhan, so_kien, ngay_giao_du_kien, ngay_giao_thuc_te, ngay_tao) VALUES
-- 1. dang_van_chuyen
('VĐ-HN-HCMC-001', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), '123 Đường Láng, Hà Nội', '789 Nguyễn Huệ, Quận 1, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'dang_van_chuyen', 2.50, 30.0, 20.0, 15.0, 1500000.00, 'Hàng dễ vỡ, xin nhẹ tay', '0922223333', 1, CURRENT_TIMESTAMP + INTERVAL '3 days', NULL, CURRENT_TIMESTAMP - INTERVAL '2 days'),
-- 2. cho_xu_ly
('VĐ-DN-HCMC-002', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), '456 Lê Duẩn, Đà Nẵng', '234 Trần Hưng Đạo, Quận 5, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'cho_xu_ly', 0.80, 20.0, 15.0, 10.0, 500000.00, 'Giao giờ hành chính', '0933334444', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
-- 3. da_giao
('VĐ-HN-DN-003', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), '123 Đường Láng, Hà Nội', '100 Nguyễn Văn Linh, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 10.00, 50.0, 40.0, 30.0, 3000000.00, 'Gọi trước khi giao', '0944445555', 2, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours', CURRENT_TIMESTAMP - INTERVAL '5 days'),
-- 4. dang_van_chuyen
('VĐ-HN-DN-004', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), '15 Trần Hưng Đạo, Hà Nội', '50 Lê Lợi, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'dang_van_chuyen', 5.00, 35.0, 25.0, 20.0, 1000000.00, 'Hàng linh kiện điện tử', '0955556666', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
-- 5. that_lac
('VĐ-HCMC-HN-005', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), '99 Nguyễn Văn Linh, TP. HCM', '12 Khâm Thiên, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'that_lac', 1.20, 25.0, 15.0, 15.0, 2000000.00, 'Giá trị cao', '0966667777', 1, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '6 days'),
-- 6. dang_van_chuyen
('VĐ-CT-HN-006', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), '99 Mậu Thân, Cần Thơ', '15 Trần Hưng Đạo, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'dang_van_chuyen', 12.50, 60.0, 50.0, 40.0, 4500000.00, 'Hàng nặng', '0977778888', 3, CURRENT_TIMESTAMP + INTERVAL '4 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
-- 7. da_giao
('VĐ-HP-DN-007', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), '45 Lạch Tray, Hải Phòng', '456 Lê Duẩn, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'da_giao', 3.00, 30.0, 20.0, 20.0, 1200000.00, 'Giao bưu cục', '0988889999', 1, CURRENT_TIMESTAMP - INTERVAL '12 hours', CURRENT_TIMESTAMP - INTERVAL '13 hours', CURRENT_TIMESTAMP - INTERVAL '3 days'),
-- 8. cho_xu_ly
('VĐ-HN-CT-008', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), '12 Phạm Hùng, Hà Nội', '99 Mậu Thân, Cần Thơ', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'cho_xu_ly', 1.50, 25.0, 20.0, 10.0, 800000.00, 'Nhạy cảm nhiệt độ', '0911112222', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '3 hours'),
-- 9. da_giao
('VĐ-HCMC-DN-009', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'info@hoasen.vn'), '183 Nguyễn Văn Trỗi, TP. HCM', '456 Lê Duẩn, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 8.50, 45.0, 35.0, 25.0, 1800000.00, 'Kim loại, nặng', '0933332222', 2, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '2 days 3 hours', CURRENT_TIMESTAMP - INTERVAL '6 days'),
-- 10. hoan_hang
('VĐ-DN-HN-010', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), '456 Lê Duẩn, Đà Nẵng', '123 Đường Láng, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'hoan_hang', 4.00, 35.0, 25.0, 15.0, 950000.00, 'Khách từ chối nhận', '0944443333', 1, CURRENT_TIMESTAMP - INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '5 days'),
-- 11-30
('VĐ-HN-HP-011', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), '123 Đường Láng, Hà Nội', '45 Lạch Tray, Hải Phòng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'da_giao', 1.80, 20.0, 15.0, 15.0, 350000.00, 'Nhẹ nhàng', '0955554444', 1, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 1 hour', CURRENT_TIMESTAMP - INTERVAL '2 days'),
('VĐ-CT-HCMC-012', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'tuan.dang@email.com'), '88 Đồng Khởi, Biên Hòa', '183 Nguyễn Văn Trỗi, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'dang_van_chuyen', 20.00, 80.0, 60.0, 50.0, 6000000.00, 'Hàng cồng kềnh', '0966665555', 4, CURRENT_TIMESTAMP + INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
('VĐ-HP-HCMC-013', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), '12 Đường Lê Thánh Tông, Hải Phòng', '183 Nguyễn Văn Trỗi, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'cho_xu_ly', 0.50, 15.0, 10.0, 5.0, 120000.00, 'Tài liệu mật', '0977776666', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour'),
('VĐ-DN-HP-014', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'mai.bui@email.com'), '12 Trần Phú, Nha Trang', '12 Đường Lê Thánh Tông, Hải Phòng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 15.00, 70.0, 50.0, 40.0, 4000000.00, 'Hàng gia dụng', '0988887777', 3, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours', CURRENT_TIMESTAMP - INTERVAL '5 days'),
('VĐ-HCMC-CT-015', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'binh.tran@email.com'), '789 Nguyễn Huệ, TP. HCM', '99 Mậu Thân, Cần Thơ', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'hoan_hang', 3.50, 30.0, 20.0, 20.0, 1300000.00, 'Sai số điện thoại', '0999998888', 1, CURRENT_TIMESTAMP - INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '6 days'),
('VĐ-HN-HN-016', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), '123 Đường Láng, Hà Nội', '9 Điện Biên Phủ, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'da_giao', 2.00, 25.0, 20.0, 15.0, 450000.00, 'Giao chiều', '0912233445', 1, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours', CURRENT_TIMESTAMP - INTERVAL '2 days'),
('VĐ-HP-HN-017', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'long.do@email.com'), '50 Lạch Tray, Hải Phòng', '9 Điện Biên Phủ, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 12.00, 45.0, 40.0, 30.0, 2500000.00, 'Hàng dễ vỡ', '0913344556', 2, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 1 hour', CURRENT_TIMESTAMP - INTERVAL '3 days'),
('VĐ-DN-Vinh-018', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@donga.vn'), '12 Hàm Nghi, Đà Nẵng', '222 Lê Lợi, Vinh', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'dang_van_chuyen', 4.50, 30.0, 25.0, 20.0, 980000.00, NULL, '0914455667', 1, CURRENT_TIMESTAMP + INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
('VĐ-Vinh-HN-019', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'chi.nguyen@email.com'), '222 Lê Lợi, Vinh', '9 Điện Biên Phủ, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 1.00, 20.0, 10.0, 10.0, 200000.00, 'Quà tặng', '0915566778', 1, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '22 hours', CURRENT_TIMESTAMP - INTERVAL '3 days'),
('VĐ-HCMC-NT-020', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'logistic.team@vinamilk.com.vn'), '10 Tân Trào, TP. HCM', '45 Trần Phú, Nha Trang', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'dang_van_chuyen', 50.00, 100.0, 80.0, 70.0, 15000000.00, 'Sữa hộp xuất khẩu, giữ mát', '0916677889', 10, CURRENT_TIMESTAMP + INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
('VĐ-NT-HCMC-021', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'binh.vuong@email.com'), '45 Trần Phú, Nha Trang', '10 Tân Trào, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 1.50, 25.0, 15.0, 10.0, 600000.00, 'Đặc sản Nha Trang', '0917788990', 1, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '2 days 1 hour', CURRENT_TIMESTAMP - INTERVAL '5 days'),
('VĐ-HN-HCMC-022', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'son.trinh@email.com'), '9 Điện Biên Phủ, Hà Nội', '261 Khánh Hội, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'dang_van_chuyen', 0.50, 15.0, 15.0, 10.0, 1200000.00, 'Hồ sơ gấp', '0918899001', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '10 hours'),
('VĐ-HCMC-HN-023', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'import.fpt@fpt.com.vn'), '261 Khánh Hội, TP. HCM', '9 Điện Biên Phủ, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'cho_xu_ly', 8.00, 40.0, 30.0, 25.0, 12000000.00, 'Điện thoại FPT Shop', '0919900112', 2, CURRENT_TIMESTAMP + INTERVAL '4 days', NULL, CURRENT_TIMESTAMP - INTERVAL '5 hours'),
('VĐ-DN-HCMC-024', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), '456 Lê Duẩn, Đà Nẵng', '261 Khánh Hội, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'da_giao', 3.20, 25.0, 25.0, 20.0, 850000.00, 'Giao giờ hành chính', '0920011223', 1, CURRENT_TIMESTAMP - INTERVAL '12 hours', CURRENT_TIMESTAMP - INTERVAL '11 hours', CURRENT_TIMESTAMP - INTERVAL '2 days'),
('VĐ-CT-HCMC-025', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'thanh.ly@email.com'), '77 Quang Trung, Cần Thơ', '183 Nguyễn Văn Trỗi, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'da_giao', 1.10, 20.0, 20.0, 10.0, 750000.00, 'Trái cây tươi', '0921122334', 1, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours', CURRENT_TIMESTAMP - INTERVAL '3 days'),
('VĐ-HCMC-CT-026', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'shipment@phongphu.com'), '48 Tăng Nhơn Phú, TP. HCM', '77 Quang Trung, Cần Thơ', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'dang_van_chuyen', 35.00, 90.0, 70.0, 60.0, 8000000.00, 'Hàng may mặc Phong Phú', '0922233445', 5, CURRENT_TIMESTAMP + INTERVAL '2 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
('VĐ-HP-DN-027', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'long.do@email.com'), '50 Lạch Tray, Hải Phòng', '12 Hàm Nghi, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'cho_xu_ly', 6.00, 35.0, 30.0, 20.0, 1100000.00, NULL, '0923344556', 1, CURRENT_TIMESTAMP + INTERVAL '3 days', NULL, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
('VĐ-HN-DN-028', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), '123 Đường Láng, Hà Nội', '12 Hàm Nghi, Đà Nẵng', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Hỏa Tốc'), 'dang_van_chuyen', 2.80, 30.0, 20.0, 20.0, 3400000.00, 'Máy ảnh du lịch', '0924455667', 1, CURRENT_TIMESTAMP + INTERVAL '1 day', NULL, CURRENT_TIMESTAMP - INTERVAL '18 hours'),
('VĐ-DN-HN-029', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), '15 Trần Hưng Đạo, Đà Nẵng', '9 Điện Biên Phủ, Hà Nội', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Tiết Kiệm'), 'da_giao', 14.50, 50.0, 45.0, 35.0, 5000000.00, 'Cây cảnh Bonsai', '0925566778', 2, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day 5 hours', CURRENT_TIMESTAMP - INTERVAL '5 days'),
('VĐ-HN-HCMC-030', (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), '12 Phạm Hùng, Hà Nội', '261 Khánh Hội, TP. HCM', (SELECT ma_loai_dich_vu FROM loai_dich_vu WHERE ten_loai = 'Chuyển Phát Nhanh'), 'cho_xu_ly', 0.90, 20.0, 15.0, 10.0, 300000.00, NULL, '0926677889', 1, CURRENT_TIMESTAMP + INTERVAL '3 days', NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour');

-- ==========================================
-- 8. CHÈN BẢNG HÓA ĐƠN (30 hóa đơn)
-- Bao phủ trạng thái: dm_trang_thai_hoa_don ('chua_thanh_toan', 'da_thanh_toan', 'qua_han')
-- ==========================================
INSERT INTO hoa_don (ma_van_don, ma_khach_hang, tong_truoc_thue, thue, tong_tien, trang_thai, han_thanh_toan, thoi_gian_thanh_toan, ngay_tao) VALUES
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '2 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HCMC-002'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), 50000.00, 5000.00, 55000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-004'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), 30000.00, 3000.00, 33000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-HN-005'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), 30000.00, 3000.00, 33000.00, 'qua_han', CURRENT_DATE - 3, NULL, CURRENT_TIMESTAMP - INTERVAL '6 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-CT-HN-006'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '12 hours', CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HP-DN-007'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '3 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-CT-008'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), 50000.00, 5000.00, 55000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '3 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-DN-009'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'info@hoasen.vn'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '6 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HN-010'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HP-011'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '1 day 12 hours', CURRENT_TIMESTAMP - INTERVAL '2 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-CT-HCMC-012'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'tuan.dang@email.com'), 15000.00, 1500.00, 16500.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HP-HCMC-013'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), 50000.00, 5000.00, 55000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HP-014'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'mai.bui@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '4 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-CT-015'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'binh.tran@email.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '6 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '2 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HP-HN-017'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'long.do@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 5, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '3 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-Vinh-018'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@donga.vn'), 30000.00, 3000.00, 33000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-Vinh-HN-019'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'chi.nguyen@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '12 hours', CURRENT_TIMESTAMP - INTERVAL '3 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-NT-020'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'logistic.team@vinamilk.com.vn'), 30000.00, 3000.00, 33000.00, 'chua_thanh_toan', CURRENT_DATE + 5, NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-NT-HCMC-021'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'binh.vuong@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-022'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'son.trinh@email.com'), 50000.00, 5000.00, 55000.00, 'chua_thanh_toan', CURRENT_DATE + 3, NULL, CURRENT_TIMESTAMP - INTERVAL '10 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-HN-023'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'import.fpt@fpt.com.vn'), 15000.00, 1500.00, 16500.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '5 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HCMC-024'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'contact@minhlong.com'), 30000.00, 3000.00, 33000.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '6 hours', CURRENT_TIMESTAMP - INTERVAL '2 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-CT-HCMC-025'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'thanh.ly@email.com'), 50000.00, 5000.00, 55000.00, 'da_thanh_toan', CURRENT_DATE + 4, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '3 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-CT-026'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'shipment@phongphu.com'), 30000.00, 3000.00, 33000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 day'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HP-DN-027'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'long.do@email.com'), 15000.00, 1500.00, 16500.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '2 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-028'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'an.nguyen@email.com'), 50000.00, 5000.00, 55000.00, 'chua_thanh_toan', CURRENT_DATE + 2, NULL, CURRENT_TIMESTAMP - INTERVAL '18 hours'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HN-029'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'nam.le@email.com'), 15000.00, 1500.00, 16500.00, 'da_thanh_toan', CURRENT_DATE + 7, CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '5 days'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-030'), (SELECT ma_khach_hang FROM khach_hang WHERE email = 'admin@thantoc.vn'), 30000.00, 3000.00, 33000.00, 'chua_thanh_toan', CURRENT_DATE + 7, NULL, CURRENT_TIMESTAMP - INTERVAL '1 hour');

-- ==========================================
-- 9. CHÈN BẢNG CHẶNG VẬN CHUYỂN (16 chặng xe)
-- Bao phủ loại: dm_loai_chang ('lay_hang', 'trung_chuyen', 'giao_hang')
-- Bao phủ trạng thái: dm_trang_thai_chang ('chua_bat_dau', 'dang_di_chuyen', 'hoan_thanh')
-- ==========================================
INSERT INTO chang_van_chuyen (ma_chang, loai_chang, ma_kho_xuat_phat, ma_kho_dich, ma_phuong_tien, ma_tai_xe, trang_thai, thoi_gian_khoi_hanh, thoi_gian_den) VALUES
-- 1. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000001', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29C-123.45'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'nam.le@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '1 day'),
-- 2. dang_di_chuyen, trung_chuyen
('c0000000-0000-0000-0000-000000000002', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51D-987.65'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'duc.pham@logistics.com'), 'dang_di_chuyen', CURRENT_TIMESTAMP - INTERVAL '10 hours', NULL),
-- 3. hoan_thanh, lay_hang (Không có kho xuất phát - First mile)
('c0000000-0000-0000-0000-000000000003', 'lay_hang', NULL, (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29A-888.88'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'tai.ngo@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours', CURRENT_TIMESTAMP - INTERVAL '2 days 2 hours'),
-- 4. dang_di_chuyen, trung_chuyen
('c0000000-0000-0000-0000-000000000004', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Khu Vực Cửu Long'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '65C-111.22'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'hung.tran@logistics.com'), 'dang_di_chuyen', CURRENT_TIMESTAMP - INTERVAL '3 hours', NULL),
-- 5. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000005', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Cảng Hải Phòng'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '15D-333.44'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'thang.hoang@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours'),
-- 6. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000006', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51R-012.34'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'dung.bui@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '6 days', CURRENT_TIMESTAMP - INTERVAL '5 days'),
-- 7. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000007', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29R-007.89'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'hoang.nguyen@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '5 days', CURRENT_TIMESTAMP - INTERVAL '4 days'),
-- 8. hoan_thanh, giao_hang (Không có kho đích - Last mile)
('c0000000-0000-0000-0000-000000000008', 'giao_hang', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), NULL, (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '43A-555.55'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'viet.vu@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours'),
-- 9. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000009', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Cảng Hải Phòng'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '15C-444.44'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'khoa.dang@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '1 day 22 hours'),
-- 10. dang_di_chuyen, trung_chuyen
('c0000000-0000-0000-0000-000000000010', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Phân Phối Bắc Trung Bộ'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '43C-666.66'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'hai.nguyen@logistics.com'), 'dang_di_chuyen', CURRENT_TIMESTAMP - INTERVAL '12 hours', NULL),
-- 11. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000011', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Phân Phối Bắc Trung Bộ'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '37C-888.88'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'toan.tran@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '2 days', CURRENT_TIMESTAMP - INTERVAL '1 day 18 hours'),
-- 12. dang_di_chuyen, trung_chuyen
('c0000000-0000-0000-0000-000000000012', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Khu Vực Nam Trung Bộ'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51R-012.34'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'dung.bui@logistics.com'), 'dang_di_chuyen', CURRENT_TIMESTAMP - INTERVAL '8 hours', NULL),
-- 13. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000013', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Khu Vực Nam Trung Bộ'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51D-987.65'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'duc.pham@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '3 days', CURRENT_TIMESTAMP - INTERVAL '2 days 18 hours'),
-- 14. dang_di_chuyen, trung_chuyen
('c0000000-0000-0000-0000-000000000014', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29R-007.89'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'hoang.nguyen@logistics.com'), 'dang_di_chuyen', CURRENT_TIMESTAMP - INTERVAL '10 hours', NULL),
-- 15. hoan_thanh, trung_chuyen
('c0000000-0000-0000-0000-000000000015', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Trung Chuyển Miền Trung'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Nam'), (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '51D-987.65'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'duc.pham@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '1 day 12 hours', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours'),
-- 16. chua_bat_dau, trung_chuyen (Phục vụ kiểm thử Lập kế hoạch - Chưa gán xe, chưa gán tài xế, chưa chạy)
('c0000000-0000-0000-0000-000000000016', 'trung_chuyen', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Khu Vực Duyên Hải'), NULL, NULL, 'chua_bat_dau', NULL, NULL),
-- 17. hoan_thanh, giao_hang (Giao hàng nội thành Hà Nội)
('c0000000-0000-0000-0000-000000000017', 'giao_hang', (SELECT ma_kho FROM kho WHERE ten_kho = 'Kho Tổng Miền Bắc'), NULL, (SELECT ma_phuong_tien FROM phuong_tien WHERE bien_so = '29A-888.88'), (SELECT ma_tai_xe FROM tai_xe WHERE email = 'tai.ngo@logistics.com'), 'hoan_thanh', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours');

-- ==========================================
-- 10. CHÈN BẢNG TRUNG GIAN CHI TIẾT CHẶNG (chi_tiet_chang)
-- ==========================================
INSERT INTO chi_tiet_chang (ma_chang, ma_van_don, trang_thai_quet_ma) VALUES
-- Vận đơn 1: Lấy hàng (C3) -> Chặng 14 (HN-SG trực tiếp)
('c0000000-0000-0000-0000-000000000003', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'da_giao_den_kho'),
('c0000000-0000-0000-0000-000000000014', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'da_len_xe'),
-- Vận đơn 3: Lấy hàng (C3) -> Trung chuyển (C1) -> Giao Đà Nẵng (C8)
('c0000000-0000-0000-0000-000000000003', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'da_giao_den_kho'),
('c0000000-0000-0000-0000-000000000001', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'da_giao_den_kho'),
('c0000000-0000-0000-0000-000000000008', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'da_giao_den_khach'),
-- Vận đơn 4: HN-DN (C1)
('c0000000-0000-0000-0000-000000000001', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-004'), 'da_giao_den_kho'),
-- Vận đơn 6: Chặng 4 (CT-SG)
('c0000000-0000-0000-0000-000000000004', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-CT-HN-006'), 'da_len_xe'),
-- Vận đơn 9: SG-DN (C6)
('c0000000-0000-0000-0000-000000000006', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-DN-009'), 'da_giao_den_kho'),
-- Vận đơn 10: DN-HN (C7)
('c0000000-0000-0000-0000-000000000007', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HN-010'), 'da_giao_den_kho'),
-- Vận đơn 11: HN-HP (C5)
('c0000000-0000-0000-0000-000000000005', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HP-011'), 'da_giao_den_kho'),
-- Vận đơn 17: HP-HN (C9)
('c0000000-0000-0000-0000-000000000009', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HP-HN-017'), 'da_giao_den_kho'),
-- Vận đơn 18: DN-Vinh (C10)
('c0000000-0000-0000-0000-000000000010', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-Vinh-018'), 'da_len_xe'),
-- Vận đơn 19: Vinh-HN (C11)
('c0000000-0000-0000-0000-000000000011', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-Vinh-HN-019'), 'da_giao_den_kho'),
-- Vận đơn 20: SG-NT (C12)
('c0000000-0000-0000-0000-000000000012', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-NT-020'), 'da_len_xe'),
-- Vận đơn 21: NT-SG (C13)
('c0000000-0000-0000-0000-000000000013', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-NT-HCMC-021'), 'da_giao_den_kho'),
-- Vận đơn 22: HN-SG Express (C14)
('c0000000-0000-0000-0000-000000000014', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-022'), 'da_len_xe'),
-- Vận đơn 24: DN-SG (C15)
('c0000000-0000-0000-0000-000000000015', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-HCMC-024'), 'da_giao_den_kho'),
-- Vận đơn 5: SG-HN (C2 trực tiếp)
('c0000000-0000-0000-0000-000000000002', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-HN-005'), 'da_len_xe'),
-- Vận đơn 16: Lấy hàng (C3) -> Giao Hà Nội (C17) (Đơn hàng nội tỉnh đi qua 1 kho)
('c0000000-0000-0000-0000-000000000003', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'da_giao_den_kho'),
('c0000000-0000-0000-0000-000000000017', (SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'da_giao_den_khach');

-- ==========================================
-- 11. CHÈN BẢNG SỰ KIỆN THEO DÕI (su_kien_theo_doi)
-- Bao phủ loại trạng thái timeline: dm_trang_thai_theo_doi ('da_tiep_nhan', 'dang_trung_chuyen', 'dang_giao', 'da_giao')
-- ==========================================
-- Timeline Vận đơn 1
INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu) VALUES
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'da_tiep_nhan', 21.01234, 105.81234, '123 Đường Láng, Đống Đa, Hà Nội', CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours', 'Nhận gói hàng từ bưu tá thu gom.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'dang_trung_chuyen', 21.0012, 105.8432, 'Kho Tổng Miền Bắc (Hà Nội)', CURRENT_TIMESTAMP - INTERVAL '2 days 2 hours', 'Hàng nhập kho bưu cục Hà Nội.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'dang_trung_chuyen', 21.0012, 105.8432, 'Kho Tổng Miền Bắc', CURRENT_TIMESTAMP - INTERVAL '10 hours', 'Xuất kho Hà Nội, chất lên xe container chuyên chở đi Sài Gòn.');

-- Timeline Vận đơn 3 (Giao hoàn thành)
INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu) VALUES
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'da_tiep_nhan', 21.01234, 105.81234, '123 Đường Láng, Đống Đa, Hà Nội', CURRENT_TIMESTAMP - INTERVAL '5 days 4 hours', 'Nhận gói hàng từ bưu tá thu gom.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'dang_trung_chuyen', 21.0012, 105.8432, 'Kho Tổng Miền Bắc (Hà Nội)', CURRENT_TIMESTAMP - INTERVAL '5 days 2 hours', 'Hàng nhập kho bưu cục Hà Nội.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'dang_trung_chuyen', 16.0654, 108.2109, 'Kho Trung Chuyển Miền Trung (Đà Nẵng)', CURRENT_TIMESTAMP - INTERVAL '4 days', 'Hàng đã trung chuyển tới Đà Nẵng.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'dang_giao', 16.0654, 108.2109, 'Kho Trung Chuyển Miền Trung', CURRENT_TIMESTAMP - INTERVAL '1 day 5 hours', 'Tài xế Vũ Quốc Việt nhận hàng đi giao.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-003'), 'da_giao', 16.0678, 108.2234, '100 Nguyễn Văn Linh, Đà Nẵng', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours', 'Người nhận ký xác nhận giao hàng thành công.');

-- Timeline Vận đơn 22 (Hỏa tốc đi nhanh)
INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu) VALUES
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-022'), 'da_tiep_nhan', 21.0300, 105.8400, 'Địa chỉ người gửi: 9 Điện Biên Phủ, Hà Nội', CURRENT_TIMESTAMP - INTERVAL '10 hours', 'Nhận tài liệu hỏa tốc.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-022'), 'dang_trung_chuyen', 21.0012, 105.8432, 'Kho Tổng Miền Bắc', CURRENT_TIMESTAMP - INTERVAL '8 hours', 'Đã chất lên xe container chuyên chở hỏa tốc đi Sài Gòn.');

-- Timeline Vận đơn 16 (Giao hoàn thành nội tỉnh)
INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu) VALUES
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'da_tiep_nhan', 21.01234, 105.81234, '123 Đường Láng, Đống Đa, Hà Nội', CURRENT_TIMESTAMP - INTERVAL '2 days 4 hours', 'Nhận gói hàng từ bưu tá thu gom.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'dang_trung_chuyen', 21.0012, 105.8432, 'Kho Tổng Miền Bắc (Hà Nội)', CURRENT_TIMESTAMP - INTERVAL '2 days 2 hours', 'Hàng nhập kho bưu cục Hà Nội.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'dang_giao', 21.0012, 105.8432, 'Kho Tổng Miền Bắc', CURRENT_TIMESTAMP - INTERVAL '1 day 4 hours', 'Tài xế Ngô Văn Tài nhận hàng đi giao.'),
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HN-016'), 'da_giao', 21.0300, 105.8400, '9 Điện Biên Phủ, Ba Đình, Hà Nội', CURRENT_TIMESTAMP - INTERVAL '1 day 2 hours', 'Người nhận ký xác nhận giao hàng thành công.');

-- ==========================================
-- 12. CHÈN BẢNG SỰ CỐ (su_co)
-- Bao phủ loại sự cố: dm_loai_su_co ('that_lac', 'hong_hoc', 'giao_cham', 'khac')
-- Bao phủ mức độ: dm_muc_do ('thap', 'trung_binh', 'cao')
-- Bao phủ trạng thái sự cố: dm_trang_thai_su_co ('dang_xu_ly', 'da_xu_ly')
-- ==========================================
INSERT INTO su_co (ma_van_don, ma_chang, loai_su_co, mo_ta, muc_do, trang_thai, thoi_gian_bao_cao, thoi_gian_xu_ly) VALUES
-- Sự cố 1: giao_cham, trung_binh, da_xu_ly
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'), 'c0000000-0000-0000-0000-000000000014', 'giao_cham', 'Ùn tắc nghiêm trọng tại Đèo Hải Vân làm chậm chuyến xe 2 giờ.', 'trung_binh', 'da_xu_ly', CURRENT_TIMESTAMP - INTERVAL '1 day 12 hours', CURRENT_TIMESTAMP - INTERVAL '1 day 10 hours'),
-- Sự cố 2: hong_hoc, thap, dang_xu_ly
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HN-DN-004'), 'c0000000-0000-0000-0000-000000000001', 'hong_hoc', 'Hộp các-tông bên ngoài bị ẩm nước nhẹ do mưa dông dọc đường, hàng bên trong khô ráo.', 'thap', 'dang_xu_ly', CURRENT_TIMESTAMP - INTERVAL '15 hours', NULL),
-- Sự cố 3: that_lac, cao, dang_xu_ly
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-HN-005'), 'c0000000-0000-0000-0000-000000000002', 'that_lac', 'Kiểm đếm xe tải 51D-987.65 tại kho HN phát hiện thiếu mã đơn hàng này.', 'cao', 'dang_xu_ly', CURRENT_TIMESTAMP - INTERVAL '4 days', NULL),
-- Sự cố 4: giao_cham, thap, da_xu_ly
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-DN-Vinh-018'), 'c0000000-0000-0000-0000-000000000010', 'giao_cham', 'Xe tải 43C-666.66 bị nổ lốp tại Quảng Bình, chờ cứu hộ 1.5 giờ.', 'thap', 'da_xu_ly', CURRENT_TIMESTAMP - INTERVAL '10 hours', CURRENT_TIMESTAMP - INTERVAL '8 hours'),
-- Sự cố 5: khac, cao, dang_xu_ly (Sự cố tại Kho không thuộc Chặng nào - ma_chang = NULL)
((SELECT ma_van_don FROM van_don WHERE ma_theo_doi = 'VĐ-HCMC-CT-015'), NULL, 'khac', 'Kiện hàng bị ngập nước cục bộ trong kho bãi do rò rỉ đường ống nước của bưu cục.', 'cao', 'dang_xu_ly', CURRENT_TIMESTAMP - INTERVAL '2 days', NULL);

-- KÍCH HOẠT LẠI TRIGGERS SAU KHI NẠP DỮ LIỆU XONG
ALTER TABLE van_don ENABLE TRIGGER ALL;

