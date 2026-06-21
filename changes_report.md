# BÁO CÁO CẢI TIẾN VÀ NÂNG CẤP HỆ THỐNG CƠ SỞ DỮ LIỆU LOGISTICS

Tài liệu này tổng hợp chi tiết các nâng cấp về mặt cấu trúc cơ sở dữ liệu, tự động hóa nghiệp vụ (Triggers, Functions, Views), tối ưu hóa hiệu năng truy vấn (Indexes, Query Plans), và các công cụ kết nối mở rộng (GUI Desktop, Benchmark) đã được tích hợp thành công vào dự án.

---

## 1. BẢNG TỔNG HỢP CẢI TIẾN HỆ THỐNG

| Thành phần | Trạng thái ban đầu | Cải tiến & Nâng cấp (Hiện tại) |
| :--- | :--- | :--- |
| **Thiết kế CSDL & Tài liệu** | Hệ thống bảng tĩnh đơn giản | - Đồng bộ nhất quán 100% giữa lược đồ vật lý, tài liệu [database_documentation.md](./database_documentation.md) và sơ đồ quan hệ [schema.dbml](./schema.dbml).<br>- Bổ sung mô tả chi tiết bối cảnh, thực thể và yêu cầu nghiệp vụ hệ thống.<br>- Tích hợp các ràng buộc dữ liệu toàn vẹn (**CHECK**) và quy tắc ràng buộc mềm khóa ngoại (**ON DELETE SET NULL**). |
| **Stored Functions & Procedures** | Không có hàm nghiệp vụ | Bổ sung hàm [fn_tinh_cuoc_van_chuyen](./CreateTable.sql#L227) tính cước tự động và **Thủ tục [sp_cap_nhat_hoa_don_qua_han](./CreateTable.sql#L336)** tự động quét và chuyển trạng thái công nợ quá hạn của hóa đơn. |
| **Triggers** | Không có trigger tự động | **Tích hợp 5 Triggers tự động hóa & bảo vệ toàn vẹn dữ liệu:**<br>1. Tự động khởi tạo hóa đơn (`hoa_don`) khi tạo vận đơn mới.<br>2. Tự động ghi nhận thời gian giao hàng thực tế (`ngay_giao_thuc_te`) khi đã giao thành công.<br>3. Tự động ghi timeline hành trình khi bưu gửi thay đổi trạng thái.<br>4. Tự động tính lại cước phí hóa đơn khi sửa kích thước/trọng lượng vận đơn.<br>5. Tự động chặn hành vi xếp quá tải trọng tối đa của phương tiện vận chuyển chặng. |
| **Database Views** | Không có View báo cáo | **Xây dựng 2 Views hỗ trợ kết xuất dữ liệu:**<br>1. `v_hanh_trinh_chi_tiet`: Trực quan hóa chặng đi và thông tin bưu tá.<br>2. `v_bao_cao_doanh_thu_khach_hang`: Phục vụ đối soát công nợ tài chính của doanh nghiệp. |
| **Indexes (Hiệu năng)** | Chỉ có chỉ mục Khóa chính | **Đóng thêm 6 B-Tree Indexes** trên toàn bộ các cột khóa ngoại thường xuyên tham gia phép `JOIN` và các trường thời gian phục vụ sắp xếp nhằm triệt tiêu quét tuần tự (Seq Scan). |
| **Query Plans** | Các câu lệnh truy vấn tĩnh | Tích hợp kịch bản kiểm thử Trigger trực quan và các câu lệnh phân tích hiệu năng truy vấn chi tiết bằng `EXPLAIN ANALYZE` trong [Queries.sql](./Queries.sql). |
| **GUI Application** | Chưa có giao diện người dùng | Phát triển ứng dụng Desktop quản trị bằng **Java Swing** [LogisticsGUI.java](./java-app/src/com/logistics/gui/LogisticsGUI.java) (Modern Dark Mode):<br>- Bảng điều khiển kết nối cơ sở dữ liệu linh hoạt.<br>- Tự động tải hành trình vận đơn khi kết nối thành công.<br>- Trực quan hóa trạng thái và hóa đơn bằng mã màu (Xanh/Cam/Đỏ) chuyên nghiệp. |
| **Benchmark Tool** | Chưa có công cụ đo đạc | Phát triển ứng dụng đo đạc hiệu năng **Java** [BenchmarkApp.java](./java-app/src/com/logistics/benchmark/BenchmarkApp.java) chạy đo đạc độ trễ truy vấn thực tế và tự động xuất dữ liệu ra tệp [performance_report.md](./performance_report.md). |

---

## 2. CHI TIẾT CÁC THAY ĐỔI THEO TỆP TIN

### 2.1. Tệp định nghĩa cấu trúc: [CreateTable.sql](./CreateTable.sql)
*   **Kiểm soát dữ liệu đầu vào:** Thêm các ràng buộc `CHECK` cho tọa độ kinh/vĩ độ (Kinh độ $[-180, 180]$, Vĩ độ $[-90, 90]$), trọng lượng/kích thước bắt buộc phải lớn hơn 0, số tiền không âm, và thời gian chặng đi hợp lý.
*   **Ràng buộc khóa ngoại an toàn:** Bổ sung cấu hình `ON DELETE SET NULL` ở các khóa ngoại của chặng vận chuyển, phương tiện và tài xế để đảm bảo hệ thống hoạt động ổn định khi có tài nguyên bị loại bỏ hoặc thay đổi.
*   **Xử lý trạng thái ngoại lệ:** Mở rộng enum hành trình để hỗ trợ trạng thái Thất lạc (`that_lac`) và Hoàn hàng (`hoan_hang`), đồng thời tối ưu hóa hàm trigger `trg_tu_dong_ghi_su_kien` để tự động hóa việc chèn dòng lịch sử cho các trạng thái này.

### 2.2. Tệp nạp dữ liệu mẫu: [InsertData.sql](./InsertData.sql)
*   **Quản lý luồng chèn dữ liệu:** Thêm lệnh vô hiệu hóa tạm thời các Trigger tự động hóa trước khi chèn tập dữ liệu mẫu lớn và kích hoạt lại ngay sau khi hoàn thành. Việc này giúp đảm bảo dữ liệu mẫu tĩnh được nạp một cách toàn vẹn và nhanh chóng.

### 2.3. Tệp kịch bản truy vấn: [Queries.sql](./Queries.sql)
*   **Tối ưu hóa mã nguồn truy vấn:** Viết lại các câu truy vấn phức tạp để tận dụng trực tiếp hai View `v_hanh_trinh_chi_tiet` và `v_bao_cao_doanh_thu_khach_hang`.
*   **Ca kiểm thử tự động:** Thêm các câu lệnh mô phỏng nghiệp vụ thực tế (tạo vận đơn mới để kiểm tra trigger sinh hóa đơn, cập nhật trạng thái đã giao để kiểm tra trigger cập nhật thời gian, và cập nhật trạng thái sự cố để kiểm tra timeline tự động).

### 2.4. Tài liệu thuyết minh: [database_documentation.md](./database_documentation.md)
*   **Bổ sung Chương I:** Viết mới phần Tiêu điểm dự án và Yêu cầu nghiệp vụ (Focus Description) để làm rõ bối cảnh ứng dụng thực tế của hệ thống Logistics.
*   **Mô tả kỹ thuật nâng cao:** Cập nhật tài liệu thuyết minh chi tiết cho các hàm tự động, trigger, view, index và cấu hình mã nguồn mới được bổ sung.

### 2.5. Ứng dụng Desktop quản trị và Đo hiệu năng: [java-app/](./java-app/)
*   **Trực quan hóa dữ liệu:** Sử dụng mã màu (Đỏ cho sự cố thất lạc/hóa đơn quá hạn, Cam cho hoàn hàng/chưa thanh toán, Xanh lục cho đã giao/đã thanh toán, Xanh dương cho tài xế đang chạy chặng).
*   **Tự động hóa UX:** Khi kết nối cơ sở dữ liệu thành công, ứng dụng tự động tải dữ liệu của cả 3 tab (Package Tracking, Invoices & Finance, Drivers Workload) và hiển thị thông tin hành trình mặc định.
*   **Benchmark tích hợp:** [BenchmarkApp.java](./java-app/src/com/logistics/benchmark/BenchmarkApp.java) thực hiện đo đạc độ trễ truy vấn tự động và cập nhật trực tiếp vào file báo cáo hiệu năng.

### 2.6. Sơ đồ đặc tả: [schema.dbml](./schema.dbml)
*   Đồng bộ hóa toàn bộ các chỉnh sửa vật lý (enum mới, quy tắc xóa khóa ngoại `ON DELETE SET NULL`) vào tệp đặc tả sơ đồ DBML.
