# Logistics Management System (LMS) - Hệ thống Quản lý Vận chuyển & CSDL Logistics

Dự án phát triển Cơ sở dữ liệu và ứng dụng quản trị hệ thống vận tải, theo dõi hành trình bưu gửi, hiệu suất tài xế và đối soát công nợ hóa đơn của doanh nghiệp Logistics.

---

## 📂 Danh mục tài nguyên dự án (Project Structure)

| Tên tệp tin / Thư mục | Mô tả chi tiết |
| :--- | :--- |
| **[database_documentation.md](./database_documentation.md)** | Tài liệu thuyết minh đầy đủ các chương (Bối cảnh, thực thể, Trigger, Function, View, Index). |
| **[CreateTable.sql](./CreateTable.sql)** | File định nghĩa cấu trúc bảng CSDL (Schema DDL), kiểu Enum, ràng buộc `CHECK`, quy tắc xóa khóa ngoại `ON DELETE SET NULL`, các hàm Stored Functions và Triggers. |
| **[InsertData.sql](./InsertData.sql)** | Dữ liệu mẫu hoàn chỉnh phục vụ kiểm thử và mô phỏng thực tế. |
| **[Queries.sql](./Queries.sql)** | Các kịch bản truy vấn nghiệp vụ nâng cao, chạy thử nghiệm Trigger và lệnh đo đạc hiệu năng `EXPLAIN ANALYZE`. |
| **[schema.dbml](./schema.dbml)** | File đặc tả quan hệ CSDL định dạng DBML để đồng bộ trực quan. |
| **[java-app/](./java-app/)** | Thư mục chứa mã nguồn ứng dụng Java OOP (Swing GUI Dashboard & Benchmark Tool) kết nối PostgreSQL. |
| **[performance_report.md](./performance_report.md)** | Báo cáo chi tiết kết quả đo đạc hiệu năng và kế hoạch thực thi câu lệnh. |
| **[changes_report.md](./changes_report.md)** | Báo cáo tóm tắt các nâng cấp, cải tiến cấu trúc vật lý và logic CSDL so với phiên bản sơ khởi. |

---

## 🚀 Hướng dẫn vận hành hệ thống (How to Run)

### 1. Khởi tạo Cơ sở dữ liệu (PostgreSQL)
Mở Terminal tại thư mục dự án và thực hiện các lệnh sau để nạp cấu trúc bảng và dữ liệu mẫu vào cơ sở dữ liệu của bạn:

```bash
# Nạp cấu trúc bảng, triggers và các đối tượng CSDL
psql -U <your_username> -d <your_database> -f CreateTable.sql

# Nạp dữ liệu mẫu
psql -U <your_username> -d <your_database> -f InsertData.sql
```

### 2. Biên dịch và Khởi chạy ứng dụng (Java OOP)
Toàn bộ mã nguồn Java và thư viện JDBC Driver đã được đóng gói sẵn trong thư mục `java-app/`.

Bạn mở Terminal/Command Prompt tại thư mục `java-app/` và thực thi:

#### Biên dịch mã nguồn Java
*   **Trên Windows:**
    ```cmd
    compile.bat
    ```
*   **Trên macOS / Linux:**
    ```bash
    ./compile.sh
    ```

#### Khởi chạy Giao diện điều hành (Swing GUI Dashboard)
*   **Trên Windows:**
    ```cmd
    run_gui.bat
    ```
*   **Trên macOS / Linux:**
    ```bash
    ./run_gui.sh
    ```
*Giao diện sẽ hiển thị bảng điều khiển kết nối. Nhập thông tin tài khoản và mật khẩu của PostgreSQL rồi nhấn **Connect DB** để tự động liên kết dữ liệu.*

#### Khởi chạy Đo đạc hiệu năng truy vấn (Benchmark)
*   **Trên Windows:**
    ```cmd
    run_benchmark.bat
    ```
*   **Trên macOS / Linux:**
    ```bash
    ./run_benchmark.sh
    ```
*Ứng dụng sẽ tự động chạy đo thời gian trung bình của 5 câu truy vấn nghiệp vụ chính và tự động ghi đè báo cáo chi tiết vào tệp [performance_report.md](./performance_report.md).*


---

## ✨ Các tính năng nổi bật đã được nâng cấp

1. **Ràng buộc dữ liệu an toàn:** Tích hợp kiểm soát tọa độ địa lý, tải trọng xe, kích thước bưu gửi, và đảm bảo giá tiền không âm trực tiếp ở mức vật lý (`CHECK` constraints).
2. **Khóa ngoại mềm dẻo:** Thiết lập `ON DELETE SET NULL` giúp hệ thống không bị lỗi dây chuyền khi xóa/cập nhật thông tin tài xế hay phương tiện cũ.
3. **Tự động hóa nghiệp vụ bằng Triggers:** 
   * Tự tạo hóa đơn khi phát sinh vận đơn mới.
   * Tự cập nhật thời gian giao hàng thực tế.
   * Tự ghi dòng thời gian hành trình khi có sự kiện di chuyển hoặc sự cố (Thất lạc, Hoàn hàng).
4. **Tối ưu hóa hiệu năng cực cao:** Đóng chỉ mục (Index) trên toàn bộ khóa ngoại và trường thời gian hay sắp xếp giúp triệt tiêu Seq Scan, phản hồi truy vấn dưới 1.5ms.
5. **Giao diện Modern Dark Mode:** Hiển thị trực quan dữ liệu theo các thẻ màu trực quan hóa trạng thái (Đỏ: sự cố/quá hạn, Cam: hoàn hàng/chưa thanh toán, Xanh lục: hoàn thành, Xanh dương: tài xế đang chạy).
