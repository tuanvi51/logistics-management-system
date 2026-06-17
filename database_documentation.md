# TÀI LIỆU THIẾT KẾ CƠ SỞ DỮ LIỆU HỆ THỐNG LOGISTICS

Tài liệu này tổng hợp toàn bộ danh sách các bảng thực thể, thuộc tính và các mối quan hệ (cardinality) trong hệ thống cơ sở dữ liệu Logistics để đội ngũ phát triển (teammate) đối chiếu và kiểm tra.

---

## I. DANH SÁCH CÁC BẢNG THỰC THỂ (11 BẢNG)

### 1. Bảng `khach_hang` (Khách hàng)
Lưu trữ thông tin định danh và địa chỉ liên hệ của người gửi hàng.

*   `ma_khach_hang` (UUID, Primary Key): Khóa chính tự động sinh (UUID v7).
*   `ho_ten` (VARCHAR(200), NOT NULL): Họ và tên khách hàng hoặc tên đại diện.
*   `email` (VARCHAR(254), NOT NULL): Địa chỉ email liên hệ.
*   `so_dien_thoai` (VARCHAR(20)): Số điện thoại.
*   `ten_cong_ty` (VARCHAR(200)): Tên công ty (nếu là doanh nghiệp).
*   `loai_khach_hang` (ENUM, NOT NULL): Loại khách hàng (`ca_nhan` hoặc `doanh_nghiep`).
*   `duong` (VARCHAR(300)): Địa chỉ đường.
*   `thanh_pho` (VARCHAR(100)): Thành phố.
*   `tinh` (VARCHAR(100)): Tỉnh/Bang.
*   `ma_buu_chinh` (VARCHAR(20)): Mã bưu chính.
*   `quoc_gia` (VARCHAR(100)): Quốc gia.
*   `vi_do` (DOUBLE PRECISION): Tọa độ vĩ độ địa lý.
*   `kinh_do` (DOUBLE PRECISION): Tọa độ kinh độ địa lý.
*   `ngay_tao` (TIMESTAMPTZ, DEFAULT now()): Thời điểm tạo tài khoản.

---

### 2. Bảng `loai_dich_vu` (Loại dịch vụ)
Định nghĩa các gói cước vận chuyển và thời gian cam kết.

*   `ma_loai_dich_vu` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ten_loai` (VARCHAR(50), NOT NULL): Tên gói cước (ví dụ: Hỏa Tốc, Nhanh, Tiết Kiệm).
*   `mo_ta` (TEXT): Mô tả chi tiết dịch vụ.
*   `gia_co_ban` (NUMERIC(10,2), NOT NULL): Cước phí cơ bản.
*   `so_ngay_toi_thieu` (INT, NOT NULL): Thời gian giao tối thiểu (ngày).
*   `so_ngay_toi_da` (INT, NOT NULL): Thời gian giao tối đa (ngày).
*   `trang_thai_hoat_dong` (BOOLEAN, DEFAULT true): Gói dịch vụ còn mở hay không.

---

### 3. Bảng `phuong_tien` (Phương tiện)
Quản lý danh sách phương tiện tham gia vận chuyển hàng hóa.

*   `ma_phuong_tien` (UUID, Primary Key): Khóa chính tự động sinh.
*   `loai_phuong_tien` (ENUM, NOT NULL): Loại xe (`xe_tai`, `xe_may`, `container`).
*   `bien_so` (VARCHAR(20), UNIQUE, NOT NULL): Biển số xe (Duy nhất).
*   `tai_trong_kg` (NUMERIC(10,2), NOT NULL): Tải trọng tối đa (kg).
*   `the_tich_m3` (NUMERIC(10,2)): Thể tích thùng chứa hàng ($m^3$).
*   `trang_thai` (ENUM, NOT NULL): Trạng thái xe (`san_sang`, `dang_su_dung`, `bao_tri`).
*   `vi_do_hien_tai` (DOUBLE PRECISION): Định vị vĩ độ hiện tại.
*   `kinh_do_hien_tai` (DOUBLE PRECISION): Định vị kinh độ hiện tại.
*   `lan_cap_nhat_cuoi` (TIMESTAMPTZ): Lần cuối cùng cập nhật định vị.

---

### 4. Bảng `tai_xe` (Tài xế)
Hồ sơ nhân sự chịu trách nhiệm vận hành phương tiện.

*   `ma_tai_xe` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ho_ten` (VARCHAR(200), NOT NULL): Họ tên tài xế.
*   `so_dien_thoai` (VARCHAR(20)): Số điện thoại di động.
*   `email` (VARCHAR(254)): Địa chỉ email.
*   `bang_lai` (VARCHAR(50), UNIQUE, NOT NULL): Số bằng lái xe (Duy nhất).
*   `ma_phuong_tien` (UUID, Foreign Key): Xe được bàn giao/biên chế mặc định (Có thể NULL).
*   `trang_thai` (ENUM, NOT NULL): Trạng thái tài xế (`san_sang`, `dang_giao_hang`, `nghi_phep`).

---

### 5. Bảng `kho` (Kho bãi / Bưu cục)
Quản lý trung tâm khai thác, phân loại và lưu kho hàng hóa.

*   `ma_kho` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ten_kho` (VARCHAR(200), NOT NULL): Tên kho bãi/bưu cục.
*   `duong` (VARCHAR(300), NOT NULL): Số nhà, tên đường.
*   `thanh_pho` (VARCHAR(100), NOT NULL): Thành phố.
*   `tinh` (VARCHAR(100)): Tỉnh/Thành trực thuộc.
*   `ma_buu_chinh` (VARCHAR(20), NOT NULL): Mã bưu chính của khu vực.
*   `quoc_gia` (VARCHAR(100), NOT NULL): Quốc gia.
*   `vi_do` (DOUBLE PRECISION): Tọa độ vĩ độ.
*   `kinh_do` (DOUBLE PRECISION): Tọa độ kinh độ.
*   `suc_chua` (INT): Sức chứa tối đa (số khối hàng hoặc kiện hàng).
*   `loai_kho` (ENUM, NOT NULL): Loại kho (`tong` - kho tổng, `trung_chuyen` - kho trung chuyển, `dia_phuong` - bưu cục).
*   `trang_thai` (ENUM, NOT NULL): Tình trạng hoạt động (`hoat_dong`, `tam_dung`).

---

### 6. Bảng `van_don` (Vận đơn / Đơn hàng)
Thực thể cốt lõi chứa thông tin bưu gửi và các thông số vật lý của hàng hóa.

*   `ma_van_don` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ma_theo_doi` (VARCHAR(30), UNIQUE, NOT NULL): Mã Tracking đơn hàng (Duy nhất để tra cứu).
*   `ma_khach_hang` (UUID, Foreign Key, NOT NULL): Mã khách hàng gửi đơn.
*   `dia_chi_gui` (VARCHAR(500), NOT NULL): Địa chỉ chi tiết nơi gửi hàng.
*   `dia_chi_nhan` (VARCHAR(500), NOT NULL): Địa chỉ chi tiết nơi nhận hàng.
*   `ma_loai_dich_vu` (UUID, Foreign Key, NOT NULL): Gói dịch vụ áp dụng.
*   `trang_thai` (ENUM, NOT NULL): Trạng thái đơn (`cho_xu_ly`, `dang_van_chuyen`, `da_giao`, `that_lac`, `hoan_hang`).
*   `trong_luong_kg` (NUMERIC(10,2), NOT NULL): Trọng lượng quy đổi (kg).
*   `chieu_dai_cm` (REAL): Chiều dài hộp hàng.
*   `chieu_rong_cm` (REAL): Chiều rộng hộp hàng.
*   `chieu_cao_cm` (REAL): Chiều cao hộp hàng.
*   `gia_tri_khai_bao` (NUMERIC(12,2)): Giá trị khai báo của hàng hóa (để bảo hiểm).
*   `chi_dan_dac_biet` (TEXT): Ghi chú cho shipper (ví dụ: Hàng dễ vỡ, giao giờ hành chính).
*   `sdt_nguoi_nhan` (VARCHAR(20)): Số điện thoại người nhận.
*   `so_kien` (INT, NOT NULL, DEFAULT 1): Số lượng kiện hàng nhỏ thuộc vận đơn này (CHECK >= 1).
*   `ngay_giao_du_kien` (TIMESTAMPTZ): Ngày cam kết giao hàng tối đa.
*   `ngay_giao_thuc_te` (TIMESTAMPTZ): Ngày ký nhận thực tế.
*   `ngay_tao` (TIMESTAMPTZ, DEFAULT now()): Ngày tạo đơn.

---

### 7. Bảng `chang_van_chuyen` (Chặng vận chuyển / Chuyến xe)
Đại diện cho một chuyến xe lấy hàng, xe trung chuyển liên kho hoặc xe đi giao hàng chặng cuối.

*   `ma_chang` (UUID, Primary Key): Khóa chính tự động sinh.
*   `loai_chang` (ENUM, NOT NULL): Loại chặng (`lay_hang`, `trung_chuyen`, `giao_hang`).
*   `ma_kho_xuat_phat` (UUID, Foreign Key): Kho khởi hành (Có thể NULL nếu đi lấy hàng từ nhà dân).
*   `ma_kho_dich` (UUID, Foreign Key): Kho đích đến (Có thể NULL nếu đi giao hàng tận nhà khách).
*   `ma_phuong_tien` (UUID, Foreign Key): Xe thực tế vận hành chặng này (Có thể NULL ở giai đoạn lập kế hoạch).
*   `ma_tai_xe` (UUID, Foreign Key): Tài xế thực tế chạy chặng này (Có thể NULL ở giai đoạn lập kế hoạch).
*   `trang_thai` (ENUM, NOT NULL): Trạng thái chặng (`chua_bat_dau`, `dang_di_chuyen`, `hoan_thanh`).
*   `thoi_gian_khoi_hanh` (TIMESTAMPTZ): Thời điểm khởi hành thực tế.
*   `thoi_gian_den` (TIMESTAMPTZ): Thời điểm kết thúc chuyến đi.

---

### 8. Bảng `chi_tiet_chang` (Chi tiết chặng)
Bảng trung gian thể hiện danh sách vận đơn được xếp lên chặng xe vận chuyển.

*   `ma_chang` (UUID, Primary Key, Foreign Key): Liên kết đến chặng xe.
*   `ma_van_don` (UUID, Primary Key, Foreign Key): Liên kết đến vận đơn.
*   `trang_thai_quet_ma` (VARCHAR(50), DEFAULT 'da_len_xe'): Trạng thái bốc xếp hàng (ví dụ: đã lên xe, đã xuống xe bưu cục).
*   *Lưu ý*: Hai khóa ngoại `ma_chang` và `ma_van_don` gộp lại tạo thành Khóa chính tổ hợp (`Composite Primary Key`) đảm bảo tính duy nhất.

---

### 9. Bảng `su_kien_theo_doi` (Sự kiện timeline bưu gửi)
Lưu vết toàn bộ lịch sử quét mã bưu gửi để vẽ timeline hành trình cho người dùng tra cứu.

*   `ma_su_kien` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ma_van_don` (UUID, Foreign Key, NOT NULL): Kiện hàng được theo dõi.
*   `trang_thai` (ENUM, NOT NULL): Cột mốc trạng thái (`da_tiep_nhan`, `dang_trung_chuyen`, `dang_giao`, `da_giao`).
*   `vi_do` (DOUBLE PRECISION): Tọa độ định vị lúc quét mã.
*   `kinh_do` (DOUBLE PRECISION): Tọa độ định vị lúc quét mã.
*   `mo_ta_vi_tri` (VARCHAR(300)): Tên bưu cục hoặc khu vực diễn ra sự kiện.
*   `thoi_gian_su_kien` (TIMESTAMPTZ, NOT NULL): Thời điểm ghi nhận.
*   `ghi_chu` (TEXT): Chi tiết thêm (ví dụ: Người gửi gửi hàng trực tiếp tại bưu cục).

---

### 10. Bảng `su_co` (Sự cố vận chuyển)
Ghi nhận các sự việc phát sinh bất thường (trễ xe, hỏng hàng, thất lạc) phục vụ đền bù bảo hiểm và tra soát trách nhiệm.

*   `ma_su_co` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ma_van_don` (UUID, Foreign Key, NOT NULL): Vận đơn gặp sự cố.
*   `ma_chang` (UUID, Foreign Key): Sự cố xảy ra trên chặng xe nào (Có thể NULL nếu hỏng hóc xảy ra ngay trong kho bãi).
*   `loai_su_co` (ENUM, NOT NULL): Phân loại sự cố (`that_lac`, `hong_hoc`, `giao_cham`, `khac`).
*   `mo_ta` (TEXT): Mô tả chi tiết vụ việc.
*   `muc_do` (ENUM, NOT NULL): Mức độ khẩn cấp (`thap`, `trung_binh`, `cao`).
*   `trang_thai` (ENUM, NOT NULL): Trạng thái xử lý sự cố (`dang_xu_ly`, `da_xu_ly`).
*   `thoi_gian_bao_cao` (TIMESTAMPTZ, NOT NULL): Thời điểm báo cáo sự cố.
*   `thoi_gian_xu_ly` (TIMESTAMPTZ): Thời điểm khắc phục xong.

---

### 11. Bảng `hoa_don` (Hóa đơn tài chính)
Quản lý dòng tiền, thuế và trạng thái công nợ đối soát của đơn hàng.

*   `ma_hoa_don` (UUID, Primary Key): Khóa chính tự động sinh.
*   `ma_van_don` (UUID, Foreign Key, UNIQUE, NOT NULL): Đơn hàng tương ứng (Đảm bảo liên kết 1:1).
*   `ma_khach_hang` (UUID, Foreign Key, NOT NULL): Khách hàng thanh toán hóa đơn này.
*   `tong_truoc_thue` (NUMERIC(12,2), NOT NULL): Số tiền cước phí chưa thuế.
*   `thue` (NUMERIC(12,2), NOT NULL): Giá trị thuế VAT ($10\%$).
*   `tong_tien` (NUMERIC(12,2), NOT NULL): Tổng tiền phải trả đã bao gồm thuế.
*   `trang_thai` (ENUM, NOT NULL): Tình trạng thanh toán (`chua_thanh_toan`, `da_thanh_toan`, `qua_han`).
*   `han_thanh_toan` (DATE, NOT NULL): Hạn cuối thanh toán.
*   `thoi_gian_thanh_toan` (TIMESTAMPTZ): Thời điểm thanh toán thực tế.
*   `ngay_tao` (TIMESTAMPTZ, DEFAULT now()): Ngày tạo hóa đơn.

---

## II. CHI TIẾT MỐI QUAN HỆ GIỮA CÁC THỰC THỂ

| Thực thể nguồn | Bản số nguồn | Mối quan hệ | Bản số đích | Thực thể đích | Diễn giải nghiệp vụ | Khóa ngoại biểu diễn |
| :--- | :---: | :---: | :---: | :--- | :--- | :--- |
| **khach_hang** | `1` | places | `N` | **van_don** | Một khách hàng có thể tạo nhiều vận đơn, mỗi vận đơn thuộc về 1 khách gửi. | `van_don.ma_khach_hang` |
| **khach_hang** | `1` | pays | `N` | **hoa_don** | Một khách hàng chi trả cho nhiều hóa đơn khác nhau theo đợt đối soát. | `hoa_don.ma_khach_hang` |
| **van_don** | `1` | billed via | `1` | **hoa_don** | Một vận đơn tương ứng với duy nhất một hóa đơn tài chính duy nhất (Ràng buộc 1:1). | `hoa_don.ma_van_don` (UNIQUE) |
| **loai_dich_vu** | `1` | applied to | `N` | **van_don** | Một gói cước/dịch vụ áp dụng cho nhiều vận đơn của khách hàng. | `van_don.ma_loai_dich_vu` |
| **phuong_tien** | `1` | driven by | `N` | **tai_xe** | Một phương tiện được lái bởi nhiều tài xế (chia ca). Mỗi tài xế tại một thời điểm biên chế 1 xe. | `tai_xe.ma_phuong_tien` (Nullable) |
| **kho** | `1` | departs from | `N` | **chang_van_chuyen** | Một kho là điểm khởi hành của nhiều chuyến xe (chặng). | `chang_van_chuyen.ma_kho_xuat_phat` |
| **kho** | `1` | arrives at | `N` | **chang_van_chuyen** | Một kho là điểm đích tập kết của nhiều chuyến xe (chặng). | `chang_van_chuyen.ma_kho_dich` |
| **phuong_tien** | `1` | used for | `N` | **chang_van_chuyen** | Một xe tải/xe máy được trưng dụng cho nhiều chặng vận chuyển kế tiếp nhau. | `chang_van_chuyen.ma_phuong_tien` |
| **tai_xe** | `1` | drives | `N` | **chang_van_chuyen** | Một tài xế được điều động lái nhiều chặng xe vận hành khác nhau. | `chang_van_chuyen.ma_tai_xe` |
| **van_don** | `N` | transported in | `N` | **chang_van_chuyen** | Nhiều vận đơn xếp chung lên xe của chặng, và 1 vận đơn di chuyển qua nhiều chặng xe (N:N). | Phân rã qua bảng **chi_tiet_chang** |
| **van_don** | `1` | tracked by | `N` | **su_kien_theo_doi** | Một vận đơn có một timeline lưu lịch sử hành trình gồm nhiều sự kiện khác nhau. | `su_kien_theo_doi.ma_van_don` |
| **van_don** | `1` | flags | `N` | **su_co** | Một vận đơn có thể bị đánh dấu nhiều vụ việc sự cố phát sinh. | `su_co.ma_van_don` |
| **chang_van_chuyen**| `1` | occurs on | `N` | **su_co** | Sự cố phát sinh có thể diễn ra trên một chặng xe cụ thể. | `su_co.ma_chang` |
