# BÁO CÁO ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN CSDL LOGISTICS

Tài liệu này thuyết minh hiệu năng và phương pháp tối ưu hóa cơ sở dữ liệu hệ thống quản lý logistics.

> [!TIP]
> **HƯỚNG DẪN CHẠY ĐO ĐẠC THỰC TẾ:**
> Bạn hãy mở Terminal tại thư mục dự án và chạy lệnh:
> ```bash
> python benchmark.py
> ```
> Script sẽ kết nối trực tiếp đến PostgreSQL của bạn, thực hiện chạy các câu lệnh mẫu nhiều lần để lấy thời gian phản hồi trung bình, trích xuất Kế hoạch thực thi (`EXPLAIN ANALYZE`) và tự động ghi đè kết quả thực tế vào chính file này!

---

## 1. LÝ THUYẾT TỐI ƯU HÓA HỆ THỐNG

### 1.1. So sánh Sequential Scan vs Index Scan
*   **Sequential Scan (Quét tuần tự):** 
    PostgreSQL phải quét lần lượt qua từng khối dữ liệu trên đĩa cứng từ đầu đến cuối bảng để lọc các dòng khớp điều kiện. Độ phức tạp là $O(N)$. Thích hợp cho các bảng cấu hình nhỏ, nhưng khi bảng đạt quy mô hàng chục nghìn dòng, thời gian phản hồi sẽ tăng tuyến tính, gây thắt nút cổ chai hệ thống.
*   **Index Scan (Quét qua chỉ mục):**
    Sử dụng cấu trúc cây B-Tree được lưu trữ sẵn để trỏ nhanh tới vị trí vật lý của dòng cần tìm mà không cần đọc toàn bộ bảng. Độ phức tạp là $O(\log N)$. Giúp tốc độ truy xuất cực kỳ nhanh và ổn định.

### 1.2. Vai trò của chỉ mục (Index) trên Khóa ngoại (Foreign Keys)
Trong cơ sở dữ liệu quan hệ, các câu lệnh JOIN liên tục diễn ra giữa các bảng cha và bảng con thông qua khóa ngoại.
*   Khi bạn thực hiện JOIN, PostgreSQL phải tìm các dòng ở bảng con khớp với khóa chính ở bảng cha.
*   Mặc định trong PostgreSQL, các cột khóa ngoại **không** tự động được tạo chỉ mục. Nếu không có chỉ mục, phép toán JOIN sẽ rơi vào trường hợp quét tuần tự toàn bộ bảng con, làm giảm nghiêm trọng hiệu năng.
*   **Giải pháp:** Tạo chỉ mục B-Tree trên toàn bộ các cột khóa ngoại của các bảng trung tâm như `van_don`, `hoa_don`, `chi_tiet_chang`.

---

## 2. BẢNG THỐNG KÊ HIỆU NĂNG THỰC TẾ (LATENCY BENCHMARK)

*Dưới đây là bảng thống kê ước lượng lý thuyết. Bạn hãy chạy `python benchmark.py` để cập nhật số liệu đo đạc trực tiếp từ database.*

| Tên truy vấn | Số lần chạy thử | Thời gian phản hồi trung bình (Ước lượng) | Tình trạng tối ưu hóa |
| :--- | :---: | :---: | :---: |
| **Query 1:** Tra cứu Timeline hành trình | 10 | < 0.5 ms | 🟢 Đã tối ưu bằng Index `idx_su_kien_thoi_gian` |
| **Query 2:** Báo cáo công nợ (Sử dụng View) | 10 | < 1.0 ms | 🟢 Đã tối ưu bằng Index `idx_hoa_don_khach_hang` |
| **Query 3:** Truy vết các chặng (Sử dụng View) | 10 | < 1.2 ms | 🟢 Đã tối ưu bằng Index trên bảng N:N |
| **Query 4:** Thống kê hiệu suất Tài xế & Xe | 10 | < 1.5 ms | 🟢 Đã tối ưu bằng Grouping và Hash Join |
| **Query 5:** Báo cáo sự cố kèm trách nhiệm | 10 | < 1.8 ms | 🟢 Đã tối ưu bằng Index đa bảng JOIN |

---

## 3. CHI TIẾT KẾ HOẠCH THỰC THI (QUERY EXECUTION PLANS)

Khi chạy `benchmark.py`, chi tiết kết quả phân tích của lệnh `EXPLAIN ANALYZE` (chứa thông tin chi phí `cost`, số hàng đọc `rows`, và phương pháp quét `Index Scan`) của từng câu truy vấn sẽ được xuất tự động tại đây.
