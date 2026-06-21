# TÀI LIỆU THIẾT KẾ CƠ SỞ DỮ LIỆU HỆ THỐNG LOGISTICS

Tài liệu này tổng hợp bối cảnh, yêu cầu hệ thống và chi tiết thiết kế các bảng thực thể, thuộc tính, mối quan hệ trong hệ thống cơ sở dữ liệu Logistics.

---

## I. TIÊU ĐIỂM DỰ ÁN & YÊU CẦU NGHIỆP VỤ (PROJECT PROPOSAL & FOCUS DESCRIPTION)

### 1. Tên dự án (Project Title)
**Hệ thống Quản lý Vận chuyển và Logistics (Logistics Management System - LMS)**

### 2. Bối cảnh dự án (Project Context)
Trong thời đại thương mại điện tử bùng nổ, logistics đóng vai trò là mạch máu kết nối giữa người bán và người mua. Một hệ thống logistics hiệu quả đòi hỏi sự phối hợp chặt chẽ giữa nhiều thực thể động: khách hàng gửi hàng, phương tiện vận tải (xe máy, xe tải, container), đội ngũ tài xế chạy ca, hệ thống kho bãi phân loại (kho tổng miền, kho trung chuyển, bưu cục địa phương), hành trình vận chuyển đa chặng, và quy trình xử lý sự cố phát sinh. Để giải quyết bài toán này, dự án tập trung xây dựng cơ sở dữ liệu quan hệ tối ưu hóa quy trình lưu trữ, tự động hóa tính cước và hóa đơn, theo dõi hành trình đơn hàng theo thời gian thực (tracking timeline) và thống kê hiệu suất hoạt động của tài xế/phương tiện.

### 3. Mô tả hệ thống (Project Description)
Hệ thống LMS cho phép:
*   **Khách hàng:** Đăng ký tài khoản, gửi yêu cầu vận chuyển (tạo vận đơn) với các thông số vật lý (trọng lượng, dài, rộng, cao), lựa chọn gói dịch vụ (Hỏa Tốc, Nhanh, Tiết Kiệm), tự động nhận hóa đơn cước và theo dõi chi tiết lịch sử di chuyển của đơn hàng bằng mã tracking.
*   **Nhân viên Điều phối / Admin:** Quản lý tài xế, phương tiện và bưu cục; lập kế hoạch phân bổ đơn hàng lên các chặng xe vận chuyển; theo dõi và xử lý các sự cố phát sinh trên đường đi hoặc tại kho bãi; đối soát công nợ hóa đơn với khách hàng doanh nghiệp và cá nhân.
*   **Bưu tá / Tài xế:** Quản lý lịch trình chặng xe được giao, cập nhật trạng thái quét mã bốc xếp hàng hóa lên/xuống xe, đổi trạng thái giao hàng thành công để đóng mốc thời gian thực tế.

### 4. Yêu cầu chức năng chính (Core System Requirements)
*   **Tự động hóa tính cước:** Hệ thống tự động quy đổi kích thước sang trọng lượng thể tích quy chuẩn (IATA) và áp dụng biểu giá cước của gói dịch vụ để tính hóa đơn cước phí ngay khi tạo vận đơn.
*   **Theo dõi hành trình theo thời gian thực (Tracking Journey):** Lưu vết chi tiết từng sự kiện bốc xếp, trung chuyển giữa các bưu cục kèm tọa độ GPS và mốc thời gian để vẽ nên timeline hành trình bưu gửi.
*   **Quản lý sự cố & Đối soát trách nhiệm:** Ghi nhận sự cố bất thường (mưa ẩm, hỏng hóc, thất lạc) trên từng chặng xe cụ thể để quy trách nhiệm cho phương tiện và tài xế đang vận hành chặng đó.
*   **Báo cáo & Thống kê:** Tổng hợp doanh thu, công nợ hóa đơn theo từng đối tượng khách hàng; xếp hạng hiệu suất làm việc của tài xế dựa trên số chặng hoàn thành và số giờ lái thực tế.

---

## II. DANH SÁCH CÁC BẢNG THỰC THỂ (11 BẢNG)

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

*   `ma_loai_dich_vu` (INT, Primary Key): Khóa chính số nguyên tự tăng.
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
*   `ma_loai_dich_vu` (INT, Foreign Key, NOT NULL): Gói dịch vụ áp dụng.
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
*   `trang_thai` (ENUM, NOT NULL): Cột mốc trạng thái (`da_tiep_nhan`, `dang_trung_chuyen`, `dang_giao`, `da_giao`, `that_lac`, `hoan_hang`).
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

## III. CHI TIẾT MỐI QUAN HỆ GIỮA CÁC THỰC THỂ

| Thực thể nguồn | Bản số nguồn | Mối quan hệ | Bản số đích | Thực thể đích | Diễn giải nghiệp vụ | Khóa ngoại biểu diễn |
| :--- | :---: | :---: | :---: | :--- | :--- | :--- |
| **khach_hang** | `1` | places | `N` | **van_don** | Một khách hàng có thể tạo nhiều vận đơn, mỗi vận đơn thuộc về 1 khách gửi. | `van_don.ma_khach_hang` |
| **khach_hang** | `1` | pays | `N` | **hoa_don** | Một khách hàng chi trả cho nhiều hóa đơn khác nhau theo đợt đối soát. | `hoa_don.ma_khach_hang` |
| **van_don** | `1` | billed via | `1` | **hoa_don** | Một vận đơn tương ứng với duy nhất một hóa đơn tài chính duy nhất (Ràng buộc 1:1). | `hoa_don.ma_van_don` (UNIQUE) |
| **loai_dich_vu** | `1` | applied to | `N` | **van_don** | Một gói cước/dịch vụ áp dụng cho nhiều vận đơn của khách hàng. | `van_don.ma_loai_dich_vu` |
| **phuong_tien** | `1` | driven by | `N` | **tai_xe** | Một phương tiện được lái bởi nhiều tài xế (chia ca). Mỗi tài xế tại một thời điểm biên chế 1 xe. | `tai_xe.ma_phuong_tien` (Nullable) |
| **kho** | `1` | departs from | `N` | **chang_van_chuyen** | Một kho là điểm khởi hành của nhiều chuyến xe (chặng). | `chang_van_chuyen.ma_kho_xuat_phat` |
| **kho** | `1` | arrives at | `N` | **chang_van_chuyen** | Một kho là điểm đích tập kết của nhiều chuyến xe (chặng). | `chang_van_chuyen.ma_kho_dich` |
| **phuong_tien** | `1` | used for | `N` | **chang_van_chuyen** | Một phương tiện được dùng cho nhiều chặng. Phương tiện tải nặng/container dùng riêng cho chặng trung chuyển (Middle-mile), phương tiện gọn nhẹ (xe máy) dùng chung cho chặng gom (First-mile) và chặng giao (Last-mile). | `chang_van_chuyen.ma_phuong_tien` |
| **tai_xe** | `1` | drives | `N` | **chang_van_chuyen** | Một tài xế được điều động lái nhiều chặng xe vận hành khác nhau. | `chang_van_chuyen.ma_tai_xe` |
| **van_don** | `N` | transported in | `N` | **chang_van_chuyen** | Nhiều vận đơn xếp chung lên xe của chặng, và 1 vận đơn di chuyển qua nhiều chặng xe (N:N). | Phân rã qua bảng **chi_tiet_chang** |
| **van_don** | `1` | tracked by | `N` | **su_kien_theo_doi** | Một vận đơn có một timeline lưu lịch sử hành trình gồm nhiều sự kiện khác nhau. | `su_kien_theo_doi.ma_van_don` |
| **van_don** | `1` | flags | `N` | **su_co** | Một vận đơn có thể bị đánh dấu nhiều vụ việc sự cố phát sinh. | `su_co.ma_van_don` |
| **chang_van_chuyen**| `1` | occurs on | `N` | **su_co** | Sự cố phát sinh có thể diễn ra trên một chặng xe cụ thể. | `su_co.ma_chang` |

---

## IV. CÁC TÍNH NĂNG NÂNG CAO & TỐI ƯU HÓA HỆ THỐNG CSDL (DBMS FEATURES)

Nhằm đáp ứng yêu cầu nâng cao về tự động hóa nghiệp vụ và tối ưu hóa hiệu năng, hệ thống tích hợp thêm các cấu trúc hàm thủ tục, trigger, view và chỉ mục index dưới đây:

### 1. Hàm & Thủ tục lưu trữ (Stored Functions & Procedures)
*   `fn_tinh_cuoc_van_chuyen(ma_loai_dich_vu, trong_luong_kg, chieu_dai_cm, chieu_rong_cm, chieu_cao_cm, so_kien)`: 
    *   *Mục đích:* Tự động tính cước dựa trên biểu giá cơ bản, trọng lượng tính cước (sử dụng trọng lượng thực tế hoặc quy đổi thể tích theo công thức chuẩn logistics `(dài * rộng * cao) / 5000` tùy theo giá trị nào lớn hơn) và phụ phí kiện hàng bổ sung (5,000đ cho mỗi kiện từ kiện thứ 2 trở đi).
    *   *Kết quả đầu ra:* Gồm tiền cước trước thuế, tiền thuế VAT (10%), và tổng cộng tiền phải trả đã bao gồm thuế.
*   `sp_cap_nhat_vi_tri_xe(ma_phuong_tien, vi_do, kinh_do, mo_ta_vi_tri)`:
    *   *Mục đích:* Cập nhật tọa độ GPS mới nhất của xe, đồng thời tự động thêm các sự kiện timeline `dang_trung_chuyen` cho toàn bộ vận đơn trên chặng xe đang di chuyển.
*   `sp_cap_nhat_hoa_don_qua_han()`:
    *   *Mục đích:* Quét và tự động cập nhật trạng thái `'qua_han'` cho toàn bộ các hóa đơn chưa thanh toán đã quá thời hạn trả tiền (`han_thanh_toan < CURRENT_DATE`).

### 2. Trình kích hoạt tự động (Triggers)
*   `t_tu_dong_tao_hoa_don` (Kích hoạt `AFTER INSERT` trên bảng `van_don`):
    *   *Mục đích:* Khi khách hàng tạo vận đơn, trigger tự động gọi hàm `fn_tinh_cuoc_van_chuyen` để tính tiền và tự động chèn một bản ghi hóa đơn tương ứng vào bảng `hoa_don` với trạng thái `'chua_thanh_toan'` và hạn trả tiền là 7 ngày sau ngày tạo đơn.
*   `t_cap_nhat_ngay_giao` (Kích hoạt `BEFORE UPDATE` trên bảng `van_don`):
    *   *Mục đích:* Khi trạng thái đơn hàng chuyển sang `'da_giao'`, trigger tự động điền `ngay_giao_thuc_te = CURRENT_TIMESTAMP`. Nếu chuyển về trạng thái khác, ngày giao thực tế tự reset về `NULL`.
*   `t_tu_dong_ghi_su_kien` (Kích hoạt `AFTER INSERT OR UPDATE` trên bảng `van_don`):
    *   *Mục đích:* Đồng bộ trạng thái đơn hàng với bảng dòng lịch sử hành trình. Khi trạng thái đơn hàng đổi sang `'cho_xu_ly'`, `'dang_van_chuyen'`, `'da_giao'`, `'that_lac'` hoặc `'hoan_hang'`, trigger tự động chèn bản ghi tương ứng vào bảng `su_kien_theo_doi`.
*   `t_cap_nhat_hoa_don_khi_sua_van_don` (Kích hoạt `AFTER UPDATE` trên bảng `van_don`):
    *   *Mục đích:* Đồng bộ tài chính khi thông số vật lý của kiện hàng hoặc gói cước thay đổi. Trigger tự động tính lại cước phí và cập nhật thông tin số tiền tương ứng trên bảng `hoa_don`.
*   `t_kiem_tra_tai_trong_xe` (Kích hoạt `BEFORE INSERT OR UPDATE` trên bảng `chi_tiet_chang`):
    *   *Mục đích:* Đảm bảo an toàn vận hành, ngăn chặn sai sót xếp quá tải trọng lên xe chạy chặng. Nếu tổng trọng lượng các vận đơn xếp lên chặng vượt quá `tai_trong_kg` của phương tiện tương ứng, trigger sẽ từ chối lưu và ném ra lỗi.

### 3. Khung nhìn (Views)
*   `v_hanh_trinh_chi_tiet`:
    *   *Mục đích:* JOIN bảng Vận đơn qua bảng trung gian Nhiều - Nhiều [chi_tiet_chang](file:///d:/DBLAB/Prj/CreateTable.sql#L175) để hiển thị chi tiết hành trình chặng (bao gồm xe, tài xế lái xe, tên kho xuất phát, tên kho đích). Giúp rút gọn câu lệnh SELECT truy vết từ 6 bảng còn 1 bảng view duy nhất.
*   `v_bao_cao_doanh_thu_khach_hang`:
    *   *Mục đích:* Tổng hợp nhanh doanh thu trước thuế, thuế VAT, tổng tiền sau thuế, số lượng hóa đơn đã trả, chưa trả và quá hạn của từng khách hàng phục vụ công việc đối soát.

### 4. Chỉ mục hiệu năng (Indexes)
Nhằm tăng tốc các truy vấn JOIN phức tạp và các bộ sắp xếp, hệ thống thiết lập thêm các chỉ mục:
*   `idx_van_don_khach_hang` trên `van_don(ma_khach_hang)`
*   `idx_hoa_don_khach_hang` trên `hoa_don(ma_khach_hang)`
*   `idx_chi_tiet_chang_van_don` trên `chi_tiet_chang(ma_van_don)`
*   `idx_su_kien_thoi_gian` trên `su_kien_theo_doi(thoi_gian_su_kien)`

---

## V. HƯỚNG DẪN SỬ DỤNG CÁC ỨNG DỤNG BỔ TRỢ (BONUS FEATURES)

Dự án phát triển ứng dụng bổ trợ viết bằng ngôn ngữ Java (OOP) kết nối trực tiếp cơ sở dữ liệu PostgreSQL thực tế:

### 1. Ứng dụng giao diện đồ họa Desktop (Java Swing GUI Dashboard)
*   **Thư mục nguồn:** [java-app/src/com/logistics/gui/](file:///d:/DBLAB/Prj/java-app/src/com/logistics/gui/)
*   **Mục đích:** Bảng điều khiển quản trị (Swing GUI Dashboard) kết nối cơ sở dữ liệu động, hỗ trợ theo dõi trực quan trạng thái vận chuyển, hóa đơn tài chính và hiệu suất lái xe.
*   **Chức năng chính:**
    *   *Form Kết nối:* Nhập các thông tin Host, Port, DB Name, User, Password kết nối động.
    *   *Tra cứu đơn hàng (Package Tracking):* Tra cứu mã tracking (ví dụ: `VĐ-HN-HCMC-001`) hiển thị chi tiết hành trình chặng và lịch sử trạng thái theo thời gian thực (được định dạng mã màu Neon hiện đại).
    *   *Đối soát hóa đơn (Invoices & Finance):* Hiển thị bảng tổng hợp hóa đơn cước phí, VAT, người gửi và trạng thái thanh toán.
    *   *Hiệu suất nhân sự (Drivers Workload):* Thống kê xếp hạng số chặng hoàn thành và số giờ lái thực tế của tài xế.
*   **Cách khởi chạy:**
    *   Chạy file batch [compile.bat](file:///d:/DBLAB/Prj/java-app/compile.bat) để biên dịch toàn bộ code Java.
    *   Chạy file batch [run_gui.bat](file:///d:/DBLAB/Prj/java-app/run_gui.bat) để khởi chạy giao diện Swing.

### 2. Công cụ kiểm thử hiệu năng tự động (Benchmark App)
*   **Thư mục nguồn:** [java-app/src/com/logistics/benchmark/](file:///d:/DBLAB/Prj/java-app/src/com/logistics/benchmark/)
*   **Mục đích:** Đo đạc tự động tốc độ phản hồi trung bình của 5 câu truy vấn nghiệp vụ chính và tự động xuất kết quả phân tích hiệu năng ra tệp báo cáo [performance_report.md](file:///d:/DBLAB/Prj/performance_report.md).
*   **Cách khởi chạy:**
    *   Chạy file batch [run_benchmark.bat](file:///d:/DBLAB/Prj/java-app/run_benchmark.bat) trong terminal, nhập thông tin tài khoản kết nối PostgreSQL để chạy kiểm thử đo đạc.


