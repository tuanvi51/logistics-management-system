package com.logistics.benchmark;

import com.logistics.dao.DatabaseConnection;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Scanner;

public class BenchmarkApp {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        System.out.println("============================================================");
        System.out.println("   HỆ THỐNG ĐO ĐẠC & ĐÁNH GIÁ HIỆU NĂNG CƠ SỞ DỮ LIỆU LOGISTICS (JAVA)");
        System.out.println("============================================================");
        System.out.println("Nhập thông tin kết nối PostgreSQL của bạn (Nhấn Enter để dùng mặc định):");

        System.out.print("- Host [localhost]: ");
        String host = scanner.nextLine().trim();
        if (host.isEmpty()) host = "localhost";

        System.out.print("- Port [5432]: ");
        String port = scanner.nextLine().trim();
        if (port.isEmpty()) port = "5432";

        System.out.print("- Database Name [postgres]: ");
        String dbName = scanner.nextLine().trim();
        if (dbName.isEmpty()) dbName = "postgres";

        System.out.print("- User [postgres]: ");
        String user = scanner.nextLine().trim();
        if (user.isEmpty()) user = "postgres";

        System.out.print("- Password: ");
        String password = scanner.nextLine().trim();

        try {
            DatabaseConnection.getInstance().connect(host, port, dbName, user, password);
            System.out.println("\n[+] Kết nối cơ sở dữ liệu thành công!\n");
            
            runBenchmark();
            
            DatabaseConnection.getInstance().disconnect();
        } catch (SQLException e) {
            System.err.println("\n[-] Lỗi kết nối CSDL: " + e.getMessage());
            System.exit(1);
        }
    }

    private static void runBenchmark() {
        Connection conn = DatabaseConnection.getInstance().getConnection();
        if (conn == null) {
            System.err.println("[-] Lỗi: Không có kết nối CSDL hợp lệ.");
            return;
        }

        Map<String, String> queries = new LinkedHashMap<>();
        queries.put("Query 1: Tra cứu Timeline đơn hàng (JOIN đơn giản)",
                "SELECT v.ma_theo_doi, s.thoi_gian_su_kien, s.trang_thai as trang_thai_timeline, s.mo_ta_vi_tri, s.ghi_chu " +
                "FROM van_don v " +
                "JOIN su_kien_theo_doi s ON v.ma_van_don = s.ma_van_don " +
                "WHERE v.ma_theo_doi = 'VĐ-HN-HCMC-001' " +
                "ORDER BY s.thoi_gian_su_kien ASC;");
        
        queries.put("Query 2: Đối soát công nợ khách hàng (Sử dụng VIEW v_bao_cao_doanh_thu_khach_hang)",
                "SELECT ho_ten, ten_cong_ty, loai_khach_hang, tong_so_hoa_don, tong_doanh_thu_da_thue, so_hoa_don_da_tra, so_hoa_don_chua_tra " +
                "FROM v_bao_cao_doanh_thu_khach_hang " +
                "ORDER BY tong_doanh_thu_da_thue DESC;");

        queries.put("Query 3: Truy vết hành trình các chặng (Sử dụng VIEW v_hanh_trinh_chi_tiet)",
                "SELECT ma_theo_doi, loai_chang, trang_thai_chuyen_xe, diem_xuat_phat, diem_den, xe_van_chuyen, ten_tai_xe " +
                "FROM v_hanh_trinh_chi_tiet " +
                "WHERE ma_theo_doi = 'VĐ-HN-HCMC-001' " +
                "ORDER BY thoi_gian_khoi_hanh ASC;");

        queries.put("Query 4: Thống kê hiệu suất Tài xế & Xe",
                "SELECT t.ho_ten, t.bang_lai, p.bien_so, COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen " +
                "FROM tai_xe t " +
                "LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien " +
                "LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe " +
                "GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so " +
                "ORDER BY so_chuyen DESC;");

        queries.put("Query 5: Báo cáo sự cố kèm trách nhiệm (Nhiều JOIN phức tạp)",
                "SELECT s.ma_su_co, v.ma_theo_doi, kh.ho_ten, s.loai_su_co, s.muc_do, t.ho_ten, p.bien_so " +
                "FROM su_co s " +
                "JOIN van_don v ON s.ma_van_don = v.ma_van_don " +
                "JOIN khach_hang kh ON v.ma_khach_hang = kh.ma_khach_hang " +
                "LEFT JOIN chang_van_chuyen c ON s.ma_chang = c.ma_chang " +
                "LEFT JOIN tai_xe t ON c.ma_tai_xe = t.ma_tai_xe " +
                "LEFT JOIN phuong_tien p ON c.ma_phuong_tien = p.ma_phuong_tien " +
                "ORDER BY s.muc_do DESC, s.thoi_gian_bao_cao DESC;");

        List<String> reportLines = new ArrayList<>();
        reportLines.add("# BÁO CÁO ĐÁNH GIÁ HIỆU NĂNG TRUY VẤN CSDL LOGISTICS\n");
        reportLines.add("Báo cáo này được tự động tạo ra bởi công cụ `BenchmarkApp` (Java) kết nối trực tiếp đến cơ sở dữ liệu PostgreSQL thực tế.\n");
        
        reportLines.add("## 1. LÝ THUYẾT TỐI ƯU HÓA HỆ THỐNG");
        reportLines.add("*   **Seq Scan (Quét tuần tự):** RDBMS phải quét qua từng dòng của bảng dữ liệu để tìm kiếm kết quả. Thích hợp cho bảng nhỏ nhưng cực kỳ chậm khi dữ liệu lớn ($O(N)$).");
        reportLines.add("*   **Index Scan (Quét qua chỉ mục):** Sử dụng cấu trúc cây B-Tree để tìm kiếm bản ghi nhanh chóng, giúp giảm số lượng trang dữ liệu cần đọc từ ổ đĩa ($O(\\log N)$).");
        reportLines.add("*   **Chỉ mục trên khóa ngoại:** Tối ưu hóa các liên kết `JOIN` bằng việc loại bỏ Seq Scan trên bảng con, giúp hệ thống mở rộng tải ổn định khi dữ liệu lên hàng triệu bản ghi.\n");

        reportLines.add("## 2. BẢNG THỐNG KÊ HIỆU NĂNG THỰC TẾ (LATENCY BENCHMARK)");
        reportLines.add("| Tên truy vấn | Số lần chạy thử | Thời gian trung bình (ms) |");
        reportLines.add("| :--- | :---: | :---: |");

        System.out.println("[*] Đang bắt đầu đo đạc hiệu năng các câu truy vấn...");

        List<QueryPlan> queryPlans = new ArrayList<>();

        try (Statement stmt = conn.createStatement()) {
            for (Map.Entry<String, String> entry : queries.entrySet()) {
                String name = entry.getKey();
                String sql = entry.getValue();

                System.out.println("\n[+] Đang chạy đo đạc: " + name);

                int runs = 10;
                double totalTimeMs = 0;

                // Run query 10 times to measure average
                for (int i = 0; i < runs; i++) {
                    long startTime = System.nanoTime();
                    try (ResultSet rs = stmt.executeQuery(sql)) {
                        while (rs.next()) {
                            // Fetch data to make sure it runs
                            rs.getObject(1);
                        }
                    }
                    long endTime = System.nanoTime();
                    totalTimeMs += (endTime - startTime) / 1_000_000.0;
                }

                double avgTime = Math.round((totalTimeMs / runs) * 1000.0) / 1000.0;
                System.out.println("    --> Thời gian chạy trung bình: " + avgTime + " ms");
                reportLines.add(String.format("| %s | %d | %.3f ms |", name, runs, avgTime));

                // Get execution plan using EXPLAIN ANALYZE
                StringBuilder planBuilder = new StringBuilder();
                try (ResultSet rs = stmt.executeQuery("EXPLAIN ANALYZE " + sql)) {
                    while (rs.next()) {
                        planBuilder.append(rs.getString(1)).append("\n");
                    }
                }
                queryPlans.add(new QueryPlan(name, planBuilder.toString()));
            }

            reportLines.add("\n## 3. CHI TIẾT KẾ HOẠCH THỰC THI (QUERY EXECUTION PLANS)");
            for (QueryPlan qp : queryPlans) {
                reportLines.add("### " + qp.name);
                reportLines.add("```text");
                reportLines.add(qp.plan);
                reportLines.add("```\n");
            }

            // Write report to performance_report.md in the project root
            File rootDir = new File(System.getProperty("user.dir"));
            File reportFile = new File(rootDir, "performance_report.md");
            try (BufferedWriter writer = new BufferedWriter(new FileWriter(reportFile))) {
                for (String line : reportLines) {
                    writer.write(line);
                    writer.newLine();
                }
            }
            
            System.out.println("============================================================");
            System.out.println("[+] Hoàn thành đo đạc! Báo cáo đã được ghi vào file:");
            System.out.println("    " + reportFile.getAbsolutePath());
            System.out.println("============================================================");

        } catch (SQLException | IOException e) {
            System.err.println("[-] Lỗi chạy benchmark: " + e.getMessage());
        }
    }

    private static class QueryPlan {
        String name;
        String plan;

        QueryPlan(String name, String plan) {
            this.name = name;
            this.plan = plan;
        }
    }
}
