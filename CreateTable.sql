-- ==============================================================================
-- 0. KHỞI TẠO HÀM PHÁT SINH MÃ ĐỊNH DANH ĐỘC NHẤT TOÀN CẦU UUID PHIÊN BẢN 7 (UUIDv7)
-- Mục đích: Đảm bảo tính tương thích ngược cho các phiên bản PostgreSQL trước phiên bản 17.
--           UUIDv7 kết hợp mốc thời gian (timestamp) ở các bit trọng số cao, giúp duy trì
--           thứ tự sắp xếp theo trình tự thời gian khởi tạo, tối ưu hóa cấu trúc cây B-Tree
--           của các chỉ mục (indexes) và nâng cao hiệu năng chèn dữ liệu.
-- ==============================================================================
CREATE OR REPLACE FUNCTION uuid_generate_v7()
RETURNS uuid
AS $$
DECLARE
  unix_ts_ms bytea;
  uuid_bytes bytea;
BEGIN
  unix_ts_ms = substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3);
  uuid_bytes = unix_ts_ms || substring(decode(md5(random()::text || clock_timestamp()::text), 'hex') from 1 for 10);
  uuid_bytes = set_byte(uuid_bytes, 6, (get_byte(uuid_bytes, 6) & 15) | 112);
  uuid_bytes = set_byte(uuid_bytes, 8, (get_byte(uuid_bytes, 8) & 63) | 128);
  RETURN encode(uuid_bytes, 'hex')::uuid;
END
$$
LANGUAGE plpgsql
VOLATILE;
-- ==========================================
-- 1. LÀM SẠCH DATABASE (XÓA BẢNG VÀ ENUM CŨ NẾU CÓ)
-- ==========================================
DROP TABLE IF EXISTS chi_tiet_chang CASCADE;
DROP TABLE IF EXISTS hoa_don CASCADE;
DROP TABLE IF EXISTS su_co CASCADE;
DROP TABLE IF EXISTS su_kien_theo_doi CASCADE;
DROP PROCEDURE IF EXISTS sp_cap_nhat_vi_tri_xe CASCADE;
DROP PROCEDURE IF EXISTS sp_cap_nhat_hoa_don_qua_han CASCADE;
DROP FUNCTION IF EXISTS trg_cap_nhat_hoa_don_khi_sua_van_don CASCADE;
DROP FUNCTION IF EXISTS trg_kiem_tra_tai_trong_xe CASCADE;
DROP TABLE IF EXISTS chang_van_chuyen CASCADE;
DROP TABLE IF EXISTS van_don CASCADE;
DROP TABLE IF EXISTS kho CASCADE;
DROP TABLE IF EXISTS tai_xe CASCADE;
DROP TABLE IF EXISTS phuong_tien CASCADE;
DROP TABLE IF EXISTS loai_dich_vu CASCADE;
DROP TABLE IF EXISTS khach_hang CASCADE;

DROP TYPE IF EXISTS dm_loai_khach_hang CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_van_don CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_theo_doi CASCADE;
DROP TYPE IF EXISTS dm_loai_su_co CASCADE;
DROP TYPE IF EXISTS dm_muc_do CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_su_co CASCADE;
DROP TYPE IF EXISTS dm_loai_chang CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_chang CASCADE;
DROP TYPE IF EXISTS dm_loai_kho CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_kho CASCADE;
DROP TYPE IF EXISTS dm_loai_phuong_tien CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_phuong_tien CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_tai_xe CASCADE;
DROP TYPE IF EXISTS dm_trang_thai_hoa_don CASCADE;

-- ==========================================
-- 2. KHỞI TẠO KIỂU DỮ LIỆU (ENUMS)
-- ==========================================
CREATE TYPE dm_loai_khach_hang AS ENUM ('ca_nhan', 'doanh_nghiep');
CREATE TYPE dm_trang_thai_van_don AS ENUM ('cho_xu_ly', 'dang_van_chuyen', 'da_giao', 'that_lac', 'hoan_hang');
CREATE TYPE dm_trang_thai_theo_doi AS ENUM ('da_tiep_nhan', 'dang_trung_chuyen', 'dang_giao', 'da_giao', 'that_lac', 'hoan_hang');
CREATE TYPE dm_loai_su_co AS ENUM ('that_lac', 'hong_hoc', 'giao_cham', 'khac');
CREATE TYPE dm_muc_do AS ENUM ('thap', 'trung_binh', 'cao');
CREATE TYPE dm_trang_thai_su_co AS ENUM ('dang_xu_ly', 'da_xu_ly');
CREATE TYPE dm_loai_chang AS ENUM ('lay_hang', 'trung_chuyen', 'giao_hang');
CREATE TYPE dm_trang_thai_chang AS ENUM ('chua_bat_dau', 'dang_di_chuyen', 'hoan_thanh');
CREATE TYPE dm_loai_kho AS ENUM ('tong', 'trung_chuyen', 'dia_phuong');
CREATE TYPE dm_trang_thai_kho AS ENUM ('hoat_dong', 'tam_dung');
CREATE TYPE dm_loai_phuong_tien AS ENUM ('xe_tai', 'xe_may', 'container');
CREATE TYPE dm_trang_thai_phuong_tien AS ENUM ('san_sang', 'bao_tri', 'dang_su_dung');
CREATE TYPE dm_trang_thai_tai_xe AS ENUM ('san_sang', 'dang_giao_hang', 'nghi_phep');
CREATE TYPE dm_trang_thai_hoa_don AS ENUM ('chua_thanh_toan', 'da_thanh_toan', 'qua_han');

-- Lưu ý: Hàm sinh khóa chính mặc định là uuid_generate_v7() đã được định nghĩa tại Phần 0.
-- Đối với PostgreSQL phiên bản 17 trở lên, có thể thay thế bằng hàm hệ thống gen_random_uuid().

-- ==========================================
-- 3. TẠO CÁC BẢNG CỐT LÕI
-- ==========================================

CREATE TABLE khach_hang (
    ma_khach_hang UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ho_ten VARCHAR(200) NOT NULL,
    email VARCHAR(254) NOT NULL,
    so_dien_thoai VARCHAR(20),
    ten_cong_ty VARCHAR(200),
    loai_khach_hang dm_loai_khach_hang NOT NULL,
    duong VARCHAR(300),
    thanh_pho VARCHAR(100),
    tinh VARCHAR(100),
    ma_buu_chinh VARCHAR(20),
    quoc_gia VARCHAR(100),
    vi_do DOUBLE PRECISION CHECK (vi_do BETWEEN -90 AND 90),
    kinh_do DOUBLE PRECISION CHECK (kinh_do BETWEEN -180 AND 180),
    ngay_tao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE loai_dich_vu (
    ma_loai_dich_vu INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    ten_loai VARCHAR(50) NOT NULL,
    mo_ta TEXT,
    gia_co_ban NUMERIC(10,2) NOT NULL,
    so_ngay_toi_thieu INT NOT NULL,
    so_ngay_toi_da INT NOT NULL,
    trang_thai_hoat_dong BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE phuong_tien (
    ma_phuong_tien UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    loai_phuong_tien dm_loai_phuong_tien NOT NULL,
    bien_so VARCHAR(20) NOT NULL UNIQUE,
    tai_trong_kg NUMERIC(10,2) NOT NULL CHECK (tai_trong_kg > 0),
    the_tich_m3 NUMERIC(10,2) CHECK (the_tich_m3 > 0),
    trang_thai dm_trang_thai_phuong_tien NOT NULL,
    vi_do_hien_tai DOUBLE PRECISION CHECK (vi_do_hien_tai BETWEEN -90 AND 90),
    kinh_do_hien_tai DOUBLE PRECISION CHECK (kinh_do_hien_tai BETWEEN -180 AND 180),
    lan_cap_nhat_cuoi TIMESTAMPTZ
);

CREATE TABLE tai_xe (
    ma_tai_xe UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ho_ten VARCHAR(200) NOT NULL,
    so_dien_thoai VARCHAR(20),
    email VARCHAR(254),
    bang_lai VARCHAR(50) NOT NULL UNIQUE,
    ma_phuong_tien UUID REFERENCES phuong_tien(ma_phuong_tien) ON DELETE SET NULL,
    trang_thai dm_trang_thai_tai_xe NOT NULL
);

CREATE TABLE kho (
    ma_kho UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ten_kho VARCHAR(200) NOT NULL,
    duong VARCHAR(300) NOT NULL,
    thanh_pho VARCHAR(100) NOT NULL,
    tinh VARCHAR(100),
    ma_buu_chinh VARCHAR(20) NOT NULL,
    quoc_gia VARCHAR(100) NOT NULL,
    vi_do DOUBLE PRECISION CHECK (vi_do BETWEEN -90 AND 90),
    kinh_do DOUBLE PRECISION CHECK (kinh_do BETWEEN -180 AND 180),
    suc_chua INT CHECK (suc_chua > 0),
    loai_kho dm_loai_kho NOT NULL,
    trang_thai dm_trang_thai_kho NOT NULL
);

CREATE TABLE van_don (
    ma_van_don UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_theo_doi VARCHAR(30) NOT NULL UNIQUE,
    ma_khach_hang UUID NOT NULL REFERENCES khach_hang(ma_khach_hang),
    dia_chi_gui VARCHAR(500) NOT NULL,
    dia_chi_nhan VARCHAR(500) NOT NULL,
    ma_loai_dich_vu INT NOT NULL REFERENCES loai_dich_vu(ma_loai_dich_vu),
    trang_thai dm_trang_thai_van_don NOT NULL,
    trong_luong_kg NUMERIC(10,2) NOT NULL CHECK (trong_luong_kg > 0),
    chieu_dai_cm REAL CHECK (chieu_dai_cm > 0),
    chieu_rong_cm REAL CHECK (chieu_rong_cm > 0),
    chieu_cao_cm REAL CHECK (chieu_cao_cm > 0),
    gia_tri_khai_bao NUMERIC(12,2) CHECK (gia_tri_khai_bao >= 0),
    chi_dan_dac_biet TEXT,
    sdt_nguoi_nhan VARCHAR(20),
    so_kien INT NOT NULL DEFAULT 1 CHECK (so_kien >= 1),
    ngay_giao_du_kien TIMESTAMPTZ,
    ngay_giao_thuc_te TIMESTAMPTZ,
    ngay_tao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 4. BẢNG VẬN HÀNH (CHUYẾN XE & GOM HÀNG)
-- ==========================================

CREATE TABLE chang_van_chuyen (
    ma_chang UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    loai_chang dm_loai_chang NOT NULL,
    ma_kho_xuat_phat UUID REFERENCES kho(ma_kho) ON DELETE SET NULL,
    ma_kho_dich UUID REFERENCES kho(ma_kho) ON DELETE SET NULL,
    ma_phuong_tien UUID REFERENCES phuong_tien(ma_phuong_tien) ON DELETE SET NULL,
    ma_tai_xe UUID REFERENCES tai_xe(ma_tai_xe) ON DELETE SET NULL,
    trang_thai dm_trang_thai_chang NOT NULL,
    thoi_gian_khoi_hanh TIMESTAMPTZ,
    thoi_gian_den TIMESTAMPTZ,
    CONSTRAINT chk_thoi_gian CHECK (thoi_gian_den IS NULL OR thoi_gian_den >= thoi_gian_khoi_hanh)
);

CREATE TABLE chi_tiet_chang (
    ma_chang UUID REFERENCES chang_van_chuyen(ma_chang) ON DELETE CASCADE,
    ma_van_don UUID REFERENCES van_don(ma_van_don) ON DELETE CASCADE,
    trang_thai_quet_ma VARCHAR(50) DEFAULT 'da_len_xe',
    PRIMARY KEY (ma_chang, ma_van_don)
);

-- ==========================================
-- 5. BẢNG THEO DÕI, TÀI CHÍNH & SỰ CỐ
-- ==========================================

CREATE TABLE su_kien_theo_doi (
    ma_su_kien UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_van_don UUID NOT NULL REFERENCES van_don(ma_van_don) ON DELETE CASCADE,
    trang_thai dm_trang_thai_theo_doi NOT NULL,
    vi_do DOUBLE PRECISION CHECK (vi_do BETWEEN -90 AND 90),
    kinh_do DOUBLE PRECISION CHECK (kinh_do BETWEEN -180 AND 180),
    mo_ta_vi_tri VARCHAR(300),
    thoi_gian_su_kien TIMESTAMPTZ NOT NULL,
    ghi_chu TEXT
);

CREATE TABLE su_co (
    ma_su_co UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_van_don UUID NOT NULL REFERENCES van_don(ma_van_don) ON DELETE CASCADE,
    ma_chang UUID REFERENCES chang_van_chuyen(ma_chang) ON DELETE SET NULL,
    loai_su_co dm_loai_su_co NOT NULL,
    mo_ta TEXT,
    muc_do dm_muc_do NOT NULL,
    trang_thai dm_trang_thai_su_co NOT NULL,
    thoi_gian_bao_cao TIMESTAMPTZ NOT NULL,
    thoi_gian_xu_ly TIMESTAMPTZ
);

CREATE TABLE hoa_don (
    ma_hoa_don UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_van_don UUID NOT NULL UNIQUE REFERENCES van_don(ma_van_don) ON DELETE CASCADE,
    ma_khach_hang UUID NOT NULL REFERENCES khach_hang(ma_khach_hang),
    tong_truoc_thue NUMERIC(12,2) NOT NULL CHECK (tong_truoc_thue >= 0),
    thue NUMERIC(12,2) NOT NULL CHECK (thue >= 0),
    tong_tien NUMERIC(12,2) NOT NULL CHECK (tong_tien >= 0),
    trang_thai dm_trang_thai_hoa_don NOT NULL,
    han_thanh_toan DATE NOT NULL,
    thoi_gian_thanh_toan TIMESTAMPTZ,
    ngay_tao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ==============================================================================
-- ==============================================================================
-- 6. HÀM VÀ THỦ TỤC LƯU TRỮ (STORED FUNCTIONS & PROCEDURES)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- HÀM LƯU TRỮ (STORED FUNCTION): fn_tinh_cuoc_van_chuyen
-- Ý nghĩa nghiệp vụ: Tự động hóa tính toán cước phí bưu gửi và thuế VAT.
-- Logic nghiệp vụ:
--   1. Quy đổi thể tích vật lý sang trọng lượng quy đổi theo chuẩn IATA:
--      Trọng lượng quy đổi (kg) = (Chiều dài * Chiều rộng * Chiều cao) / 5000
--   2. Trọng lượng tính cước = Giá trị lớn nhất (GREATEST) giữa thực tế và quy đổi.
--   3. Cước phí trước thuế = Cước cơ bản + Trọng lượng tính cước * 5000 VND (phụ phí)
--      + Phụ phí kiện hàng phát sinh (5,000 VNĐ cho mỗi kiện từ kiện thứ 2 trở đi).
--   4. Thuế VAT áp dụng cố định mức 10%.
-- Tham số đầu vào: p_ma_loai_dich_vu, p_trong_luong_kg, kích thước cm, p_so_kien.
-- Tham số đầu ra: r_tong_truoc_thue, r_thue, r_tong_tien.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_tinh_cuoc_van_chuyen(
    p_ma_loai_dich_vu INT,
    p_trong_luong_kg NUMERIC,
    p_chieu_dai_cm REAL,
    p_chieu_rong_cm REAL,
    p_chieu_cao_cm REAL,
    p_so_kien INT,
    OUT r_tong_truoc_thue NUMERIC(12,2),
    OUT r_thue NUMERIC(12,2),
    OUT r_tong_tien NUMERIC(12,2)
)
AS $$
DECLARE
    v_gia_co_ban NUMERIC(10,2);
    v_trong_luong_the_tich NUMERIC(10,2);
    v_trong_luong_tinh_cuoc NUMERIC(10,2);
BEGIN
    -- Bước 1: Truy vấn đơn giá cơ bản của gói dịch vụ từ bảng danh mục
    SELECT gia_co_ban INTO v_gia_co_ban 
    FROM loai_dich_vu 
    WHERE ma_loai_dich_vu = p_ma_loai_dich_vu;
    
    -- Xử lý ngoại lệ nếu mã loại dịch vụ không hợp lệ
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Mã loại dịch vụ không tồn tại trên hệ thống.';
    END IF;

    -- Bước 2: Tính toán trọng lượng quy đổi thể tích theo tiêu chuẩn hàng không quốc tế IATA
    IF p_chieu_dai_cm IS NOT NULL AND p_chieu_rong_cm IS NOT NULL AND p_chieu_cao_cm IS NOT NULL THEN
        v_trong_luong_the_tich := (p_chieu_dai_cm * p_chieu_rong_cm * p_chieu_cao_cm) / 5000.0;
    ELSE
        v_trong_luong_the_tich := 0;
    END IF;

    -- Bước 3: Xác định trọng lượng tính cước bằng cách lấy giá trị lớn hơn giữa thực tế và quy đổi
    v_trong_luong_tinh_cuoc := GREATEST(p_trong_luong_kg, v_trong_luong_the_tich);

    -- Bước 4: Tính toán cước phí chi tiết (Cước cơ bản + Phụ phí theo trọng lượng + Phụ phí kiện phát sinh từ kiện thứ 2)
    r_tong_truoc_thue := v_gia_co_ban + (v_trong_luong_tinh_cuoc * 5000.00) + (GREATEST(COALESCE(p_so_kien, 1) - 1, 0) * 5000.00);
    r_thue := r_tong_truoc_thue * 0.10; -- Thuế suất giá trị gia tăng mặc định 10%
    r_tong_tien := r_tong_truoc_thue + r_thue;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------------------------
-- THỦ TỤC LƯU TRỮ (STORED PROCEDURE): sp_cap_nhat_vi_tri_xe
-- Ý nghĩa nghiệp vụ: Đồng bộ tọa độ GPS phương tiện và cập nhật timeline hành trình bưu gửi.
-- Logic xử lý:
--   1. Cập nhật tọa độ (Vĩ độ, Kinh độ) và lan_cap_nhat_cuoi của xe tải.
--   2. Truy vết các chặng vận chuyển (chang_van_chuyen) đang di chuyển của xe này.
--   3. Thêm mới lịch sử sự kiện 'dang_trung_chuyen' cho các vận đơn xếp trên xe.
-- Tham số đầu vào: p_ma_phuong_tien, p_vi_do/p_kinh_do GPS, p_mo_ta_vi_tri.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_cap_nhat_vi_tri_xe(
    p_ma_phuong_tien UUID,
    p_vi_do DOUBLE PRECISION,
    p_kinh_do DOUBLE PRECISION,
    p_mo_ta_vi_tri VARCHAR
)
AS $$
BEGIN
    -- Bước 1: Cập nhật tọa độ địa lý mới nhất của phương tiện và ghi nhận mốc thời gian cập nhật cuối
    UPDATE phuong_tien
    SET vi_do_hien_tai = p_vi_do,
        kinh_do_hien_tai = p_kinh_do,
        lan_cap_nhat_cuoi = CURRENT_TIMESTAMP
    WHERE ma_phuong_tien = p_ma_phuong_tien;

    -- Bước 2: Truy vết toàn bộ vận đơn thuộc các chặng xe đang di chuyển của phương tiện này,
    --         sau đó thực hiện thêm mới hàng loạt lịch sử sự kiện với trạng thái 'dang_trung_chuyen'
    INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu)
    SELECT 
        ct.ma_van_don,
        'dang_trung_chuyen'::dm_trang_thai_theo_doi,
        p_vi_do,
        p_kinh_do,
        p_mo_ta_vi_tri,
        CURRENT_TIMESTAMP,
        'Cập nhật hành trình tự động từ định vị thiết bị GPS của phương tiện.'
    FROM chang_van_chuyen c
    JOIN chi_tiet_chang ct ON c.ma_chang = ct.ma_chang
    WHERE c.ma_phuong_tien = p_ma_phuong_tien 
      AND c.trang_thai = 'dang_di_chuyen';
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------------------------
-- THỦ TỤC LƯU TRỮ (STORED PROCEDURE): sp_cap_nhat_hoa_don_qua_han
-- Ý nghĩa nghiệp vụ: Đối soát công nợ. Cập nhật các hóa đơn chưa thanh toán đã quá hạn.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_cap_nhat_hoa_don_qua_han()
AS $$
BEGIN
    UPDATE hoa_don
    SET trang_thai = 'qua_han'::dm_trang_thai_hoa_don
    WHERE trang_thai = 'chua_thanh_toan'::dm_trang_thai_hoa_don
      AND han_thanh_toan < CURRENT_DATE;
END;
$$ LANGUAGE plpgsql;


-- ==============================================================================
-- 7. HỆ THỐNG TRÌNH KÍCH HOẠT (TRIGGERS)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- TRIGGER 1: t_tu_dong_tao_hoa_don (AFTER INSERT ON van_don)
-- Ý nghĩa nghiệp vụ: Tự động hóa quy trình kế toán tài chính. Khi vận đơn chèn mới,
--                   kích hoạt tính cước phí và tạo hóa đơn 'chua_thanh_toan' (hạn 7 ngày).
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_tu_dong_tao_hoa_don()
RETURNS TRIGGER AS $$
DECLARE
    v_tong_truoc_thue NUMERIC(12,2);
    v_thue NUMERIC(12,2);
    v_tong_tien NUMERIC(12,2);
BEGIN
    -- Gọi hàm lưu trữ tính cước phí truyền vào các thuộc tính vật lý của bưu gửi mới (NEW)
    SELECT r_tong_truoc_thue, r_thue, r_tong_tien
    INTO v_tong_truoc_thue, v_thue, v_tong_tien
    FROM fn_tinh_cuoc_van_chuyen(NEW.ma_loai_dich_vu, NEW.trong_luong_kg, NEW.chieu_dai_cm, NEW.chieu_rong_cm, NEW.chieu_cao_cm, NEW.so_kien);

    -- Tự động khởi tạo hóa đơn tài chính liên kết trực tiếp với vận đơn vừa tạo
    INSERT INTO hoa_don (ma_van_don, ma_khach_hang, tong_truoc_thue, thue, tong_tien, trang_thai, han_thanh_toan, ngay_tao)
    VALUES (NEW.ma_van_don, NEW.ma_khach_hang, v_tong_truoc_thue, v_thue, v_tong_tien, 'chua_thanh_toan', (NEW.ngay_tao::date + 7), NEW.ngay_tao);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_tu_dong_tao_hoa_don
AFTER INSERT ON van_don
FOR EACH ROW
EXECUTE FUNCTION trg_tu_dong_tao_hoa_don();


-- ------------------------------------------------------------------------------
-- TRIGGER 2: t_cap_nhat_ngay_giao (BEFORE UPDATE ON van_don)
-- Ý nghĩa nghiệp vụ: Kiểm soát thời gian giao hàng. Khi trạng thái chuyển sang 'da_giao',
--                   tự điền ngay_giao_thuc_te = CURRENT_TIMESTAMP. Trả về NULL nếu đổi ngược lại.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_cap_nhat_ngay_giao()
RETURNS TRIGGER AS $$
BEGIN
    -- Kiểm tra điều kiện chuyển đổi trạng thái sang 'da_giao'
    IF NEW.trang_thai = 'da_giao' AND (OLD.trang_thai IS NULL OR OLD.trang_thai != 'da_giao') THEN
        NEW.ngay_giao_thuc_te := CURRENT_TIMESTAMP;
    -- Nếu trạng thái bị chuyển ngược từ 'da_giao' sang trạng thái khác, xóa mốc thời gian giao thực tế
    ELSIF NEW.trang_thai != 'da_giao' AND OLD.trang_thai = 'da_giao' THEN
        NEW.ngay_giao_thuc_te := NULL;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_cap_nhat_ngay_giao
BEFORE UPDATE ON van_don
FOR EACH ROW
EXECUTE FUNCTION trg_cap_nhat_ngay_giao();


-- ------------------------------------------------------------------------------
-- TRIGGER 3: t_tu_dong_ghi_su_kien (AFTER INSERT OR UPDATE OF trang_thai ON van_don)
-- Ý nghĩa nghiệp vụ: Đồng bộ timeline bưu gửi. Tự động ánh xạ và chèn sự kiện lịch sử
--                   vào su_kien_theo_doi mỗi khi trạng thái vận đơn thay đổi.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_tu_dong_ghi_su_kien()
RETURNS TRIGGER AS $$
DECLARE
    v_trang_thai_td dm_trang_thai_theo_doi;
    v_mo_ta_vi_tri VARCHAR(300);
    v_ghi_chu TEXT;
BEGIN
    -- Ánh xạ các trạng thái nghiệp vụ của vận đơn sang trạng thái hành trình theo dõi bưu gửi
    IF NEW.trang_thai = 'cho_xu_ly' THEN
        v_trang_thai_td := 'da_tiep_nhan';
        v_mo_ta_vi_tri := 'Hệ thống tiếp nhận';
        v_ghi_chu := 'Đơn hàng khởi tạo thành công và đang chờ bốc xếp.';
    ELSIF NEW.trang_thai = 'dang_van_chuyen' THEN
        v_trang_thai_td := 'dang_trung_chuyen';
        v_mo_ta_vi_tri := 'Đang di chuyển';
        v_ghi_chu := 'Đơn hàng đã được xếp lên xe và bắt đầu chặng di chuyển.';
    ELSIF NEW.trang_thai = 'da_giao' THEN
        v_trang_thai_td := 'da_giao';
        v_mo_ta_vi_tri := NEW.dia_chi_nhan;
        v_ghi_chu := 'Đơn hàng đã được ký nhận thành công bởi người nhận.';
    ELSIF NEW.trang_thai = 'that_lac' THEN
        v_trang_thai_td := 'that_lac';
        v_mo_ta_vi_tri := 'Mất liên lạc';
        v_ghi_chu := 'Phát hiện sự cố thất lạc đơn hàng. Hệ thống đang tiến hành điều tra truy soát.';
    ELSIF NEW.trang_thai = 'hoan_hang' THEN
        v_trang_thai_td := 'hoan_hang';
        v_mo_ta_vi_tri := 'Bắt đầu hoàn trả';
        v_ghi_chu := 'Đơn hàng không giao thành công và đang trên đường chuyển hoàn lại cho người gửi.';
    ELSE
        RETURN NEW;
    END IF;

    -- Chỉ thực hiện ghi nhận sự kiện nếu đây là hành động chèn mới (INSERT) hoặc có thay đổi trạng thái thực sự
    IF (TG_OP = 'INSERT') OR (OLD.trang_thai IS NULL OR OLD.trang_thai != NEW.trang_thai) THEN
        INSERT INTO su_kien_theo_doi (ma_van_don, trang_thai, vi_do, kinh_do, mo_ta_vi_tri, thoi_gian_su_kien, ghi_chu)
        VALUES (NEW.ma_van_don, v_trang_thai_td, NULL, NULL, v_mo_ta_vi_tri, CURRENT_TIMESTAMP, v_ghi_chu);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_tu_dong_ghi_su_kien
AFTER INSERT OR UPDATE OF trang_thai ON van_don
FOR EACH ROW
EXECUTE FUNCTION trg_tu_dong_ghi_su_kien();


-- ------------------------------------------------------------------------------
-- TRIGGER 4: t_cap_nhat_hoa_don_khi_sua_van_don (AFTER UPDATE ON van_don)
-- Ý nghĩa nghiệp vụ: Đảm bảo tính nhất quán tài chính. Khi các thuộc tính vật lý
--                   hoặc gói cước của vận đơn thay đổi, tính toán lại và cập nhật hóa đơn.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_cap_nhat_hoa_don_khi_sua_van_don()
RETURNS TRIGGER AS $$
DECLARE
    v_tong_truoc_thue NUMERIC(12,2);
    v_thue NUMERIC(12,2);
    v_tong_tien NUMERIC(12,2);
BEGIN
    -- Chỉ kích hoạt tính lại tiền khi có thay đổi thực sự liên quan đến cước phí
    IF (OLD.trong_luong_kg IS DISTINCT FROM NEW.trong_luong_kg) OR
       (OLD.chieu_dai_cm IS DISTINCT FROM NEW.chieu_dai_cm) OR
       (OLD.chieu_rong_cm IS DISTINCT FROM NEW.chieu_rong_cm) OR
       (OLD.chieu_cao_cm IS DISTINCT FROM NEW.chieu_cao_cm) OR
       (OLD.so_kien IS DISTINCT FROM NEW.so_kien) OR
       (OLD.ma_loai_dich_vu IS DISTINCT FROM NEW.ma_loai_dich_vu) THEN
       
        SELECT r_tong_truoc_thue, r_thue, r_tong_tien
        INTO v_tong_truoc_thue, v_thue, v_tong_tien
        FROM fn_tinh_cuoc_van_chuyen(NEW.ma_loai_dich_vu, NEW.trong_luong_kg, NEW.chieu_dai_cm, NEW.chieu_rong_cm, NEW.chieu_cao_cm, NEW.so_kien);

        UPDATE hoa_don
        SET tong_truoc_thue = v_tong_truoc_thue,
            thue = v_thue,
            tong_tien = v_tong_tien
        WHERE ma_van_don = NEW.ma_van_don;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_cap_nhat_hoa_don_khi_sua_van_don
AFTER UPDATE ON van_don
FOR EACH ROW
EXECUTE FUNCTION trg_cap_nhat_hoa_don_khi_sua_van_don();


-- ------------------------------------------------------------------------------
-- TRIGGER 5: t_kiem_tra_tai_trong_xe (BEFORE INSERT OR UPDATE ON chi_tiet_chang)
-- Ý nghĩa nghiệp vụ: Đảm bảo an toàn vận hành. Ngăn xếp hàng quá tải trọng phương tiện.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION trg_kiem_tra_tai_trong_xe()
RETURNS TRIGGER AS $$
DECLARE
    v_tai_trong_xe NUMERIC(10,2);
    v_tong_trong_luong_hien_tai NUMERIC(10,2);
    v_trong_luong_don_moi NUMERIC(10,2);
    v_ma_phuong_tien UUID;
BEGIN
    -- Tìm phương tiện chạy chặng này
    SELECT ma_phuong_tien INTO v_ma_phuong_tien
    FROM chang_van_chuyen
    WHERE ma_chang = NEW.ma_chang;

    -- Nếu chặng chưa gán phương tiện, bỏ qua kiểm tra tải trọng
    IF v_ma_phuong_tien IS NULL THEN
        RETURN NEW;
    END IF;

    -- Lấy tải trọng tối đa của xe
    SELECT tai_trong_kg INTO v_tai_trong_xe
    FROM phuong_tien
    WHERE ma_phuong_tien = v_ma_phuong_tien;

    -- Tính tổng trọng lượng hiện tại trên xe (loại trừ đơn hiện tại nếu là hành động cập nhật)
    SELECT COALESCE(SUM(v.trong_luong_kg), 0) INTO v_tong_trong_luong_hien_tai
    FROM chi_tiet_chang ct
    JOIN van_don v ON ct.ma_van_don = v.ma_van_don
    WHERE ct.ma_chang = NEW.ma_chang
      AND ct.ma_van_don != NEW.ma_van_don;

    -- Lấy trọng lượng đơn hàng mới xếp lên xe
    SELECT trong_luong_kg INTO v_trong_luong_don_moi
    FROM van_don
    WHERE ma_van_don = NEW.ma_van_don;

    -- Kiểm tra vượt tải trọng
    IF (v_tong_trong_luong_hien_tai + v_trong_luong_don_moi) > v_tai_trong_xe THEN
        RAISE EXCEPTION 'Xếp hàng quá tải trọng xe! Xe tải trọng %kg, đã xếp %kg, đơn mới nặng %kg.',
            v_tai_trong_xe, v_tong_trong_luong_hien_tai, v_trong_luong_don_moi;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_kiem_tra_tai_trong_xe
BEFORE INSERT OR UPDATE ON chi_tiet_chang
FOR EACH ROW
EXECUTE FUNCTION trg_kiem_tra_tai_trong_xe();


-- ==============================================================================
-- 8. KHUNG NHÌN BÁO CÁO (VIEWS)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- KHUNG NHÌN BÁO CÁO (VIEW): v_hanh_trinh_chi_tiet
-- Ý nghĩa nghiệp vụ: Hợp nhất lịch sử chặng vận tải của bưu gửi thông qua liên kết
--                   vận đơn, chặng, xe tải, tài xế và bưu cục xuất phát/tập kết.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_hanh_trinh_chi_tiet AS
SELECT 
    v.ma_theo_doi,
    v.trang_thai AS trang_thai_don_hang,
    c.ma_chang,
    c.loai_chang,
    c.trang_thai AS trang_thai_chuyen_xe,
    COALESCE(k_di.ten_kho, 'Địa chỉ người gửi (First Mile)') AS diem_xuat_phat,
    COALESCE(k_den.ten_kho, 'Địa chỉ người nhận (Last Mile)') AS diem_den,
    p.bien_so AS xe_van_chuyen,
    t.ho_ten AS ten_tai_xe,
    c.thoi_gian_khoi_hanh,
    c.thoi_gian_den
FROM van_don v
JOIN chi_tiet_chang ct ON v.ma_van_don = ct.ma_van_don
JOIN chang_van_chuyen c ON ct.ma_chang = c.ma_chang
LEFT JOIN kho k_di ON c.ma_kho_xuat_phat = k_di.ma_kho
LEFT JOIN kho k_den ON c.ma_kho_dich = k_den.ma_kho
LEFT JOIN phuong_tien p ON c.ma_phuong_tien = p.ma_phuong_tien
LEFT JOIN tai_xe t ON c.ma_tai_xe = t.ma_tai_xe;

-- ------------------------------------------------------------------------------
-- KHUNG NHÌN BÁO CÁO (VIEW): v_bao_cao_doanh_thu_khach_hang
-- Ý nghĩa nghiệp vụ: Đối soát tài chính. Thống kê tổng doanh thu (chưa thuế, VAT, sau thuế)
--                   và cơ cấu hóa đơn thanh toán (đã trả, chưa trả, quá hạn) theo từng khách hàng.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_bao_cao_doanh_thu_khach_hang AS
SELECT 
    k.ma_khach_hang,
    k.ho_ten,
    k.ten_cong_ty,
    k.loai_khach_hang,
    COUNT(h.ma_hoa_don) AS tong_so_hoa_don,
    COALESCE(SUM(h.tong_truoc_thue), 0) AS tong_doanh_thu_chua_thue,
    COALESCE(SUM(h.thue), 0) AS tong_thue_vat,
    COALESCE(SUM(h.tong_tien), 0) AS tong_doanh_thu_da_thue,
    COUNT(CASE WHEN h.trang_thai = 'da_thanh_toan' THEN 1 END) AS so_hoa_don_da_tra,
    COUNT(CASE WHEN h.trang_thai = 'chua_thanh_toan' THEN 1 END) AS so_hoa_don_chua_tra,
    COUNT(CASE WHEN h.trang_thai = 'qua_han' THEN 1 END) AS so_hoa_don_qua_han
FROM khach_hang k
LEFT JOIN hoa_don h ON k.ma_khach_hang = h.ma_khach_hang
GROUP BY k.ma_khach_hang, k.ho_ten, k.ten_cong_ty, k.loai_khach_hang;


-- ==============================================================================
-- 9. CHỈ MỤC TỐI ƯU HÓA HIỆU NĂNG (INDEXES)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- CHỈ MỤC TỐI ƯU HÓA HIỆU NĂNG TRUY VẤN (INDEXES)
-- Ý nghĩa kỹ thuật: Cấu trúc cây B-Tree giúp tối ưu hóa phép nối JOIN và mệnh đề sắp xếp.
--   - idx_van_don_khach_hang: Tăng tốc truy xuất/JOIN vận đơn theo khách hàng.
--   - idx_hoa_don_khach_hang: Tăng tốc truy xuất/JOIN hóa đơn theo khách hàng.
--   - idx_chi_tiet_chang_van_don: Tối ưu phép nối Nhiều-Nhiều (N:M) giữa đơn hàng và chặng xe.
--   - idx_su_kien_thoi_gian: Triệt tiêu chi phí sắp xếp (Sort Cost) theo thời gian của timeline.
-- ------------------------------------------------------------------------------
CREATE INDEX idx_van_don_khach_hang ON van_don(ma_khach_hang);
CREATE INDEX idx_hoa_don_khach_hang ON hoa_don(ma_khach_hang);
CREATE INDEX idx_chi_tiet_chang_van_don ON chi_tiet_chang(ma_van_don);
CREATE INDEX idx_su_kien_thoi_gian ON su_kien_theo_doi(thoi_gian_su_kien);
