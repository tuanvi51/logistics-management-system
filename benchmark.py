# ==============================================================================
# FILE: benchmark.py
# MỤC ĐÍCH: Đo đạc thời gian chạy thực tế và xuất báo cáo hiệu năng (performance_report.md)
# CÁCH CHẠY: Mở Terminal tại thư mục này và chạy lệnh: python benchmark.py
# ==============================================================================

import os
import time
import sys

try:
    import psycopg2
except ImportError:
    print("[-] Không tìm thấy thư viện psycopg2. Vui lòng chạy: pip install psycopg2-binary")
    sys.exit(1)

def clear_screen():
    os.system('cls' if os.name == 'nt' else 'clear')

def get_db_connection():
    print("=" * 60)
    print("   HỆ THỐNG ĐO ĐẠC & ĐÁNH GIÁ HIỆU NĂNG CƠ SỞ DỮ LIỆU LOGISTICS")
    print("=" * 60)
    print("Nhập thông tin kết nối PostgreSQL của bạn (Nhấn Enter để dùng mặc định):")
    
    host = input("- Host [localhost]: ").strip() or "localhost"
    port = input("- Port [5432]: ").strip() or "5432"
    dbname = input("- Database Name [postgres]: ").strip() or "postgres"
    user = input("- User [postgres]: ").strip() or "postgres"
    password = input("- Password: ").strip()

    try:
        conn = psycopg2.connect(
            host=host,
            port=port,
            dbname=dbname,
            user=user,
            password=password
        )
        print("\n[+] Kết nối cơ sở dữ liệu thành công!\n")
        return conn
    except Exception as e:
        print(f"\n[-] Lỗi kết nối CSDL: {e}")
        sys.exit(1)

def run_benchmark(conn):
    cursor = conn.cursor()
    
    # Định nghĩa các truy vấn nghiệp vụ cần đo đạc
    queries = {
        "Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản)": """
            SELECT v.ma_theo_doi, s.thoi_gian_su_kien, s.trang_thai as trang_thai_timeline, s.mo_ta_vi_tri, s.ghi_chu
            FROM van_don v
            JOIN su_kien_theo_doi s ON v.ma_van_don = s.ma_van_don
            WHERE v.ma_theo_doi = 'VĐ-HN-HCMC-001'
            ORDER BY s.thoi_gian_su_kien ASC;
        """,
        "Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang)": """
            SELECT ho_ten, ten_cong_ty, loai_khach_hang, tong_so_hoa_don, tong_doanh_thu_da_thue, so_hoa_don_da_tra, so_hoa_don_chua_tra
            FROM v_bao_cao_doanh_thu_khach_hang
            ORDER BY tong_doanh_thu_da_thue DESC;
        """,
        "Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet)": """
            SELECT ma_theo_doi, loai_chang, trang_thai_chuyen_xe, diem_xuat_phat, diem_den, xe_van_chuyen, ten_tai_xe
            FROM v_hanh_trinh_chi_tiet
            WHERE ma_theo_doi = 'VĐ-HN-HCMC-001'
            ORDER BY thoi_gian_khoi_hanh ASC;
        """,
        "Query 4: Thống kê hiệu suất Tài xế & Xe": """
            SELECT t.ho_ten, t.bang_lai, p.bien_so, COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen
            FROM tai_xe t
            LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien
            LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe
            GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so
            ORDER BY so_chuyen DESC;
        """,
        "Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp)": """
            SELECT s.ma_su_co, v.ma_theo_doi, kh.ho_ten, s.loai_su_co, s.muc_do, t.ho_ten, p.bien_so
            FROM su_co s
            JOIN van_don v ON s.ma_van_don = v.ma_van_don
            JOIN khach_hang kh ON v.ma_khach_hang = kh.ma_khach_hang
            LEFT JOIN chang_van_chuyen c ON s.ma_chang = c.ma_chang
            LEFT JOIN tai_xe t ON c.ma_tai_xe = t.ma_tai_xe
            LEFT JOIN phuong_tien p ON c.ma_phuong_tien = p.ma_phuong_tien
            ORDER BY s.muc_do DESC, s.thoi_gian_bao_cao DESC;
        """
    }

    report_content = []
    report_content.append("# BÁO CÁO ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN CSDL LOGISTICS\n")
    report_content.append("Báo cáo này được tự động tạo ra bởi công cụ `benchmark.py` kết nối trực tiếp đến cơ sở dữ liệu PostgreSQL thực tế.\n")
    
    report_content.append("## 1. LÝ THUYẾT TỐI ƯU HÓA HỆ THỐNG")
    report_content.append("*   **Seq Scan (Quét tuần tự):** RDBMS phải quét qua từng dòng của bảng dữ liệu để tìm kiếm kết quả. Thích hợp cho bảng nhỏ nhưng cực kỳ chậm khi dữ liệu lớn ($O(N)$).")
    report_content.append("*   **Index Scan (Quét qua chỉ mục):** Sử dụng cấu trúc cây B-Tree để tìm kiếm bản ghi nhanh chóng, giúp giảm số lượng trang dữ liệu cần đọc từ ổ đĩa ($O(\\log N)$).")
    report_content.append("*   **Chỉ mục trên khóa ngoại:** Tối ưu hóa các liên kết `JOIN` bằng việc loại bỏ Seq Scan trên bảng con, giúp hệ thống mở rộng tải ổn định khi dữ liệu lên hàng triệu bản ghi.\n")

    report_content.append("## 2. BẢNG THỐNG KÊ HIỆU NĂNG THỰC TẾ (LATENCY BENCHMARK)")
    report_content.append("| Tên truy vấn | Số lần chạy thử | Thời gian trung bình (ms) |")
    report_content.append("| :--- | :---: | :---: |")

    print("[*] Đang bắt đầu đo đạc hiệu năng các câu truy vấn...")

    results_data = []

    for name, sql in queries.items():
        print(f"\n[+] Đang chạy đo đạc: {name}")
        
        # 1. Chạy benchmark 10 lần lấy trung bình
        runs = 10
        total_time_ms = 0
        for _ in range(runs):
            start_time = time.perf_counter()
            cursor.execute(sql)
            cursor.fetchall()
            end_time = time.perf_counter()
            total_time_ms += (end_time - start_time) * 1000
        
        avg_time = round(total_time_ms / runs, 3)
        print(f"    --> Thời gian chạy trung bình: {avg_time} ms")
        report_content.append(f"| {name} | {runs} | {avg_time} ms |")

        # 2. Lấy kế hoạch thực thi EXPLAIN ANALYZE
        cursor.execute(f"EXPLAIN ANALYZE {sql}")
        plan_rows = cursor.fetchall()
        plan_str = "\n".join([row[0] for row in plan_rows])
        results_data.append((name, plan_str))

    report_content.append("\n## 3. CHI TIẾT KẾ HOẠCH THỰC THI (QUERY EXECUTION PLANS)")
    
    for name, plan in results_data:
        report_content.append(f"### {name}")
        report_content.append("```text")
        report_content.append(plan)
        report_content.append("```\n")

    # Ghi báo cáo vào file
    report_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "performance_report.md")
    with open(report_path, "w", encoding="utf-8") as f:
        f.write("\n".join(report_content))

    print("=" * 60)
    print(f"[+] Hoàn thành đo đạc! Báo cáo đã được ghi vào file:")
    print(f"    {report_path}")
    print("=" * 60)

    cursor.close()

if __name__ == "__main__":
    clear_screen()
    conn = get_db_connection()
    run_benchmark(conn)
    conn.close()
