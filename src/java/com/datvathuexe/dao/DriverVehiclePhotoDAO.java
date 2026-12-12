package com.datvathuexe.dao;

import com.datvathuexe.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class DriverVehiclePhotoDAO {

    public DriverVehiclePhotoDAO() {
        ensureTableExists();
    }

    private void ensureTableExists() {
        String sql =
            "CREATE TABLE IF NOT EXISTS driver_vehicle_photos (" +
            "  driver_id INT PRIMARY KEY, " +
            "  photo_1 VARCHAR(600) NULL, " +
            "  photo_2 VARCHAR(600) NULL, " +
            "  photo_3 VARCHAR(600) NULL, " +
            "  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP" +
            ")";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(sql);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Trả về mảng cố định 3 phần tử [photo1, photo2, photo3] (chuỗi rỗng nếu chưa có)
     * Dùng cho form quản lý ảnh bên Kênh Tài xế.
     */
    public String[] getPhotoSlots(int driverId) {
        String[] slots = new String[]{"", "", ""};
        String sql = "SELECT photo_1, photo_2, photo_3 FROM driver_vehicle_photos WHERE driver_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    slots[0] = safeTrim(rs.getString("photo_1"));
                    slots[1] = safeTrim(rs.getString("photo_2"));
                    slots[2] = safeTrim(rs.getString("photo_3"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return slots;
    }

    /**
     * Trả về danh sách các ảnh hợp lệ (tối đa 3 ảnh) cho Khách hàng lướt xem.
     * Nếu tài xế chưa thêm ảnh riêng thì fallback về ảnh đại diện mặc định.
     */
    public List<String> getGalleryForCustomer(int driverId, String fallbackThumbnail) {
        List<String> list = new ArrayList<>();
        String[] slots = getPhotoSlots(driverId);
        for (String url : slots) {
            if (!url.isEmpty() && !list.contains(url)) {
                list.add(url);
            }
        }
        if (list.isEmpty() && fallbackThumbnail != null && !fallbackThumbnail.trim().isEmpty()) {
            list.add(fallbackThumbnail.trim());
        }
        return list;
    }

    /**
     * Lưu tối đa 3 ảnh của xe tài xế vào MySQL.
     */
    public boolean savePhotoSlots(int driverId, String p1, String p2, String p3) {
        String sql =
            "INSERT INTO driver_vehicle_photos (driver_id, photo_1, photo_2, photo_3, updated_at) " +
            "VALUES (?, ?, ?, ?, NOW()) " +
            "ON DUPLICATE KEY UPDATE " +
            "  photo_1 = VALUES(photo_1), " +
            "  photo_2 = VALUES(photo_2), " +
            "  photo_3 = VALUES(photo_3), " +
            "  updated_at = NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            ps.setString(2, toNullIfEmpty(p1));
            ps.setString(3, toNullIfEmpty(p2));
            ps.setString(4, toNullIfEmpty(p3));
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }

    private String toNullIfEmpty(String s) {
        String t = safeTrim(s);
        return t.isEmpty() ? null : t;
    }
}