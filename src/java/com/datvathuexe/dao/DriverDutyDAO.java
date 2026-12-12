package com.datvathuexe.dao;

import com.datvathuexe.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;

public class DriverDutyDAO {

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy");

    public static class MarketState {
        private final boolean online;
        private final String updatedAtText;

        public MarketState(boolean online, String updatedAtText) {
            this.online = online;
            this.updatedAtText = updatedAtText;
        }

        public boolean isOnline() {
            return online;
        }

        public String getUpdatedAtText() {
            return updatedAtText;
        }
    }

    public DriverDutyDAO() {
        ensureTable();
    }

    private void ensureTable() {
        String sql =
            "CREATE TABLE IF NOT EXISTS driver_duty_status (" +
            "  driver_id INT PRIMARY KEY, " +
            "  is_online TINYINT(1) NOT NULL DEFAULT 1, " +
            "  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP" +
            ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(sql);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public MarketState getMarketState(int driverId) {
        String sql = "SELECT is_online, updated_at FROM driver_duty_status WHERE driver_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    boolean online = rs.getInt("is_online") == 1;
                    Timestamp ts = rs.getTimestamp("updated_at");
                    String timeText = (ts != null) ? ts.toLocalDateTime().format(FMT) : "";
                    return new MarketState(online, timeText);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        // Mặc định đang mở nhận khách (24/7) nếu tài xế chưa từng bấm Tạm ẩn xe
        return new MarketState(true, "");
    }

    public boolean setMarketOnline(int driverId, boolean online) {
        String sql =
            "INSERT INTO driver_duty_status (driver_id, is_online, updated_at) " +
            "VALUES (?, ?, CURRENT_TIMESTAMP) " +
            "ON DUPLICATE KEY UPDATE is_online = VALUES(is_online), updated_at = CURRENT_TIMESTAMP";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            ps.setInt(2, online ? 1 : 0);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}