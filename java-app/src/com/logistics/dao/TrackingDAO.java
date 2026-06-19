package com.logistics.dao;

import com.logistics.model.Shipment;
import com.logistics.model.TrackingEvent;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class TrackingDAO {
    
    public Shipment getShipmentByTrackingNumber(String trackingNumber) throws SQLException {
        Connection conn = DatabaseConnection.getInstance().getConnection();
        if (conn == null) {
            throw new SQLException("No active database connection.");
        }
        
        String sql = "SELECT ma_van_don, trang_thai, trong_luong_kg, dia_chi_nhan FROM van_don WHERE ma_theo_doi = ?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, trackingNumber);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    String id = rs.getString("ma_van_don");
                    String status = rs.getString("trang_thai");
                    double weight = rs.getDouble("trong_luong_kg");
                    String destination = rs.getString("dia_chi_nhan");
                    return new Shipment(id, status, weight, destination);
                }
            }
        }
        return null;
    }

    public List<TrackingEvent> getTrackingEvents(String shipmentId) throws SQLException {
        Connection conn = DatabaseConnection.getInstance().getConnection();
        if (conn == null) {
            throw new SQLException("No active database connection.");
        }
        
        List<TrackingEvent> events = new ArrayList<>();
        String sql = "SELECT thoi_gian_su_kien, trang_thai, mo_ta_vi_tri, ghi_chu " +
                     "FROM su_kien_theo_doi " +
                     "WHERE ma_van_don = ?::uuid " +
                     "ORDER BY thoi_gian_su_kien ASC";
                     
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, shipmentId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    events.add(new TrackingEvent(
                        rs.getTimestamp("thoi_gian_su_kien"),
                        rs.getString("trang_thai"),
                        rs.getString("mo_ta_vi_tri"),
                        rs.getString("ghi_chu")
                    ));
                }
            }
        }
        return events;
    }
}
