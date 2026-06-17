-- ==============================================================================
-- 0. TẠO HÀM MÔ PHỎNG UUID v7 (Khắc phục lỗi cho PostgreSQL phiên bản cũ)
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
CREATE TYPE dm_trang_thai_theo_doi AS ENUM ('da_tiep_nhan', 'dang_trung_chuyen', 'dang_giao', 'da_giao');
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

-- (Lưu ý: Đảm bảo mày đã chạy hàm tạo uuid_generate_v7() trước đó nếu dùng PG < 17)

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
    vi_do DOUBLE PRECISION,
    kinh_do DOUBLE PRECISION,
    ngay_tao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE loai_dich_vu (
    ma_loai_dich_vu UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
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
    tai_trong_kg NUMERIC(10,2) NOT NULL,
    the_tich_m3 NUMERIC(10,2),
    trang_thai dm_trang_thai_phuong_tien NOT NULL,
    vi_do_hien_tai DOUBLE PRECISION,
    kinh_do_hien_tai DOUBLE PRECISION,
    lan_cap_nhat_cuoi TIMESTAMPTZ
);

CREATE TABLE tai_xe (
    ma_tai_xe UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ho_ten VARCHAR(200) NOT NULL,
    so_dien_thoai VARCHAR(20),
    email VARCHAR(254),
    bang_lai VARCHAR(50) NOT NULL UNIQUE,
    ma_phuong_tien UUID REFERENCES phuong_tien(ma_phuong_tien),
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
    vi_do DOUBLE PRECISION,
    kinh_do DOUBLE PRECISION,
    suc_chua INT,
    loai_kho dm_loai_kho NOT NULL,
    trang_thai dm_trang_thai_kho NOT NULL
);

CREATE TABLE van_don (
    ma_van_don UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_theo_doi VARCHAR(30) NOT NULL UNIQUE,
    ma_khach_hang UUID NOT NULL REFERENCES khach_hang(ma_khach_hang),
    dia_chi_gui VARCHAR(500) NOT NULL,
    dia_chi_nhan VARCHAR(500) NOT NULL,
    ma_loai_dich_vu UUID NOT NULL REFERENCES loai_dich_vu(ma_loai_dich_vu),
    trang_thai dm_trang_thai_van_don NOT NULL,
    trong_luong_kg NUMERIC(10,2) NOT NULL,
    chieu_dai_cm REAL,
    chieu_rong_cm REAL,
    chieu_cao_cm REAL,
    gia_tri_khai_bao NUMERIC(12,2),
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
    ma_kho_xuat_phat UUID REFERENCES kho(ma_kho),
    ma_kho_dich UUID REFERENCES kho(ma_kho),
    ma_phuong_tien UUID REFERENCES phuong_tien(ma_phuong_tien),
    ma_tai_xe UUID REFERENCES tai_xe(ma_tai_xe),
    trang_thai dm_trang_thai_chang NOT NULL,
    thoi_gian_khoi_hanh TIMESTAMPTZ,
    thoi_gian_den TIMESTAMPTZ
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
    vi_do DOUBLE PRECISION,
    kinh_do DOUBLE PRECISION,
    mo_ta_vi_tri VARCHAR(300),
    thoi_gian_su_kien TIMESTAMPTZ NOT NULL,
    ghi_chu TEXT
);

CREATE TABLE su_co (
    ma_su_co UUID PRIMARY KEY DEFAULT uuid_generate_v7(),
    ma_van_don UUID NOT NULL REFERENCES van_don(ma_van_don) ON DELETE CASCADE,
    ma_chang UUID REFERENCES chang_van_chuyen(ma_chang),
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
    tong_truoc_thue NUMERIC(12,2) NOT NULL,
    thue NUMERIC(12,2) NOT NULL,
    tong_tien NUMERIC(12,2) NOT NULL,
    trang_thai dm_trang_thai_hoa_don NOT NULL,
    han_thanh_toan DATE NOT NULL,
    thoi_gian_thanh_toan TIMESTAMPTZ,
    ngay_tao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);