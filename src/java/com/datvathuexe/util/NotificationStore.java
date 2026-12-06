package com.datvathuexe.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class NotificationStore {

    public static void push(int userId, String title, String message, String targetUrl) {
        if (userId <= 0) return;
        String sql = "INSERT INTO notifications (user_id, title, message, target_url, is_read) VALUES (?, ?, ?, ?, 0)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, title);
            ps.setString(3, message);
            ps.setString(4, targetUrl);
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
    }

    public static List<Map<String, Object>> findByUserId(int userId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, user_id, title, message, target_url, is_read, created_at FROM notifications WHERE user_id = ? ORDER BY id DESC LIMIT 30";
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("id", rs.getLong("id"));
                    item.put("userId", rs.getInt("user_id"));
                    item.put("title", rs.getString("title"));
                    item.put("message", rs.getString("message"));
                    item.put("targetUrl", rs.getString("target_url"));
                    item.put("read", rs.getInt("is_read") == 1);
                    if (rs.getTimestamp("created_at") != null) {
                        item.put("createdAt", rs.getTimestamp("created_at").toLocalDateTime().format(fmt));
                    } else {
                        item.put("createdAt", "");
                    }
                    list.add(item);
                }
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static int countUnread(int userId) {
        String sql = "SELECT COUNT(*) FROM notifications WHERE user_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception ignored) {
        }
        return 0;
    }

    public static void markAllRead(int userId) {
        String sql = "UPDATE notifications SET is_read = 1 WHERE user_id = ? AND is_read = 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
    }
}