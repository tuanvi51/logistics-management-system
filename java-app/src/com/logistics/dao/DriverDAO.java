package com.logistics.dao;

import com.logistics.model.DriverWorkload;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class DriverDAO {
    public List<DriverWorkload> getDriverWorkloads() throws SQLException {
        Connection conn = DatabaseConnection.getInstance().getConnection();
        if (conn == null) {
            throw new SQLException("No active database connection.");
        }
        
        List<DriverWorkload> workloads = new ArrayList<>();
        String sql = "SELECT " +
                     "    t.ho_ten as ten_tai_xe, " +
                     "    t.bang_lai, " +
                     "    p.bien_so as xe_mac_dinh, " +
                     "    COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen_da_xong, " +
                     "    COUNT(CASE WHEN c.trang_thai = 'dang_di_chuyen' THEN 1 END) as so_chuyen_dang_chay, " +
                     "    ROUND(SUM(COALESCE(EXTRACT(EPOCH FROM (c.thoi_gian_den - c.thoi_gian_khoi_hanh)) / 3600, 0))::numeric, 1) as tong_so_gio_lai_thuc_te " +
                     "FROM tai_xe t " +
                     "LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien " +
                     "LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe " +
                     "GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so " +
                     "ORDER BY so_chuyen_da_xong DESC";
                     
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                workloads.add(new DriverWorkload(
                    rs.getString("ten_tai_xe"),
                    rs.getString("bang_lai"),
                    rs.getString("xe_mac_dinh"),
                    rs.getInt("so_chuyen_da_xong"),
                    rs.getInt("so_chuyen_dang_chay"),
                    rs.getDouble("tong_so_gio_lai_thuc_te")
                ));
            }
        }
        return workloads;
    }
}
