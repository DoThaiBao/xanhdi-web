package com.datvathuexe.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class ImageStore {

    private static volatile boolean tableReady = false;

    public static class ImageRecord {
        public long id;
        public int userId;
        public String targetType;
        public long targetId;
        public String fileName;
        public String contentType;
        public int fileSize;
        public byte[] data;
        public String etag;
    }

    public static void ensureTable() {
        if (tableReady) {
            return;
        }
        synchronized (ImageStore.class) {
            if (tableReady) {
                return;
            }
            String ddl = "CREATE TABLE IF NOT EXISTS uploaded_images ("
                    + "id BIGINT AUTO_INCREMENT PRIMARY KEY, "
                    + "user_id INT NOT NULL, "
                    + "target_type VARCHAR(64) NOT NULL, "
                    + "target_id BIGINT NOT NULL DEFAULT 0, "
                    + "file_name VARCHAR(255) NOT NULL, "
                    + "content_type VARCHAR(100) NOT NULL, "
                    + "file_size INT NOT NULL, "
                    + "image_data MEDIUMBLOB NOT NULL, "
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                    + "INDEX idx_img_user_target (user_id, target_type, target_id), "
                    + "INDEX idx_img_target (target_type, target_id)"
                    + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
            try (Connection conn = DBConnection.getConnection();
                 Statement st = conn.createStatement()) {
                st.execute(ddl);
                tableReady = true;
            } catch (SQLException e) {
                System.err.println("[ImageStore.ensureTable] " + e.getMessage());
            }
        }
    }

    public static long saveImage(int userId, String targetType, long targetId,
                                 String fileName, String contentType, byte[] data,
                                 boolean replaceOld) {
        if (data == null || data.length == 0) {
            return -1L;
        }
        ensureTable();
        String safeType = (targetType != null && !targetType.trim().isEmpty())
                ? targetType.trim().toUpperCase()
                : "GENERAL";
        String safeName = (fileName != null && !fileName.trim().isEmpty())
                ? fileName.trim()
                : "image.jpg";
        if (safeName.length() > 240) {
            safeName = safeName.substring(safeName.length() - 240);
        }
        String safeContentType = (contentType != null && !contentType.trim().isEmpty())
                ? contentType.trim()
                : "image/jpeg";

        try (Connection conn = DBConnection.getConnection()) {
            if (replaceOld) {
                String delSql = "DELETE FROM uploaded_images WHERE user_id = ? AND target_type = ? AND target_id = ?";
                try (PreparedStatement delPs = conn.prepareStatement(delSql)) {
                    delPs.setInt(1, userId);
                    delPs.setString(2, safeType);
                    delPs.setLong(3, targetId);
                    delPs.executeUpdate();
                }
            }

            String insertSql = "INSERT INTO uploaded_images "
                    + "(user_id, target_type, target_id, file_name, content_type, file_size, image_data) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, userId);
                ps.setString(2, safeType);
                ps.setLong(3, targetId);
                ps.setString(4, safeName);
                ps.setString(5, safeContentType);
                ps.setInt(6, data.length);
                ps.setBytes(7, data);
                if (ps.executeUpdate() > 0) {
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            return keys.getLong(1);
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[ImageStore.saveImage] " + e.getMessage());
        }
        return -1L;
    }

    public static ImageRecord findById(long id) {
        if (id <= 0) {
            return null;
        }
        ensureTable();
        String sql = "SELECT id, user_id, target_type, target_id, file_name, content_type, file_size, image_data "
                + "FROM uploaded_images WHERE id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    ImageRecord rec = new ImageRecord();
                    rec.id = rs.getLong("id");
                    rec.userId = rs.getInt("user_id");
                    rec.targetType = rs.getString("target_type");
                    rec.targetId = rs.getLong("target_id");
                    rec.fileName = rs.getString("file_name");
                    rec.contentType = rs.getString("content_type");
                    rec.fileSize = rs.getInt("file_size");
                    rec.data = rs.getBytes("image_data");
                    rec.etag = "\"img-" + rec.id + "-" + rec.fileSize + "\"";
                    return rec;
                }
            }
        } catch (SQLException e) {
            System.err.println("[ImageStore.findById] " + e.getMessage());
        }
        return null;
    }

    public static Long findLatestId(int userId, String targetType, long targetId) {
        ensureTable();
        String sql = "SELECT id FROM uploaded_images "
                + "WHERE user_id = ? AND target_type = ? AND target_id = ? "
                + "ORDER BY id DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, targetType != null ? targetType.trim().toUpperCase() : "GENERAL");
            ps.setLong(3, targetId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong("id");
                }
            }
        } catch (SQLException e) {
            System.err.println("[ImageStore.findLatestId] " + e.getMessage());
        }
        return null;
    }

    /** Gắn ảnh vừa upload tạm (khi đăng xe mới) sang đúng carId sau khi INSERT bảng cars */
    public static void bindTarget(long imageId, int userId, String targetType, long targetId) {
        if (imageId <= 0 || targetId <= 0) {
            return;
        }
        ensureTable();
        String sql = "UPDATE uploaded_images SET target_type = ?, target_id = ? WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, targetType.trim().toUpperCase());
            ps.setLong(2, targetId);
            ps.setLong(3, imageId);
            ps.setInt(4, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[ImageStore.bindTarget] " + e.getMessage());
        }
    }

    /** Xóa ảnh phụ của đúng chủ xe + loại + carId */
    public static void deleteByTarget(int userId, String targetType, long targetId) {
        if (targetId <= 0) {
            return;
        }
        ensureTable();
        String sql = "DELETE FROM uploaded_images WHERE user_id = ? AND target_type = ? AND target_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, targetType.trim().toUpperCase());
            ps.setLong(3, targetId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[ImageStore.deleteByTarget] " + e.getMessage());
        }
    }

    /** Lấy bộ 3 imageId [slot1, slot2, slot3] của 1 chiếc xe chủ cho thuê */
    public static Long[] findOwnerCarPhotoIds(long carId) {
        Long[] slots = new Long[]{null, null, null};
        if (carId <= 0) {
            return slots;
        }
        ensureTable();
        String sql = "SELECT id, target_type FROM uploaded_images "
                + "WHERE target_id = ? AND target_type IN ('OWNER_CAR_1', 'OWNER_CAR_2', 'OWNER_CAR_3') "
                + "ORDER BY id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, carId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String type = rs.getString("target_type");
                    long id = rs.getLong("id");
                    if ("OWNER_CAR_1".equals(type) && slots[0] == null) {
                        slots[0] = id;
                    } else if ("OWNER_CAR_2".equals(type) && slots[1] == null) {
                        slots[1] = id;
                    } else if ("OWNER_CAR_3".equals(type) && slots[2] == null) {
                        slots[2] = id;
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[ImageStore.findOwnerCarPhotoIds] " + e.getMessage());
        }
        return slots;
    }
}