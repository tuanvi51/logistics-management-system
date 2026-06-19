package com.logistics.dao;

import com.logistics.model.Invoice;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InvoiceDAO {
    public List<Invoice> getInvoices() throws SQLException {
        Connection conn = DatabaseConnection.getInstance().getConnection();
        if (conn == null) {
            throw new SQLException("No active database connection.");
        }
        
        List<Invoice> invoices = new ArrayList<>();
        String sql = "SELECT v.ma_theo_doi, k.ho_ten, h.tong_truoc_thue, h.thue, h.tong_tien, h.trang_thai, h.han_thanh_toan " +
                     "FROM hoa_don h " +
                     "JOIN van_don v ON h.ma_van_don = v.ma_van_don " +
                     "JOIN khach_hang k ON h.ma_khach_hang = k.ma_khach_hang " +
                     "ORDER BY h.ngay_tao DESC " +
                     "LIMIT 50";
                     
        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            while (rs.next()) {
                invoices.add(new Invoice(
                    rs.getString("ma_theo_doi"),
                    rs.getString("ho_ten"),
                    rs.getDouble("tong_truoc_thue"),
                    rs.getDouble("thue"),
                    rs.getDouble("tong_tien"),
                    rs.getString("trang_thai"),
                    rs.getDate("han_thanh_toan")
                ));
            }
        }
        return invoices;
    }
}
