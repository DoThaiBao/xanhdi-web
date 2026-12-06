package com.datvathuexe.util;

import com.datvathuexe.model.User;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class UserStore {

    private static User mapRow(ResultSet rs) throws Exception {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setStaffCode(rs.getString("staff_code"));
        u.setFullName(rs.getString("full_name"));
        u.setPhone(rs.getString("phone"));
        u.setEmail(rs.getString("email"));
        u.setPasswordHash(rs.getString("password_hash"));
        u.setRole(rs.getString("role"));
        u.setApprovalStatus(rs.getString("approval_status"));
        try {
            u.setOnline(rs.getInt("is_online") == 1);
        } catch (Exception e) {
            u.setOnline(true);
        }
        u.setPhoneVerified(rs.getInt("phone_verified") == 1);
        u.setIdNumber(rs.getString("id_number"));
        u.setLicenseNumber(rs.getString("license_number"));
        u.setLicenseClass(rs.getString("license_class"));
        u.setLicenseExpiry(rs.getString("license_expiry"));
        u.setLicenseStatus(rs.getString("license_status"));
        u.setOperatingArea(rs.getString("operating_area"));
        u.setVehicleInfo(rs.getString("vehicle_info"));
        return u;
    }

    public static void setStaffOnlineStatus(int userId, boolean online) {
        String sql = "UPDATE users SET is_online = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, online ? 1 : 0);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
    }

    public static boolean existsByPhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) return false;
        String sql = "SELECT 1 FROM users WHERE phone = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, phone.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            return false;
        }
    }

    public static User findByPhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) return null;
        String sql = "SELECT * FROM users WHERE phone = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, phone.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static User findStaffByCodeAndPhone(String staffCode, String phone) {
        if (staffCode == null || staffCode.trim().isEmpty() || phone == null || phone.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM users WHERE UPPER(staff_code) = ? AND phone = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, staffCode.trim().toUpperCase());
            ps.setString(2, phone.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static List<User> getAll() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static User save(User user) {
        if (user == null) return null;
        if (user.getId() <= 0) {
            String insertSql = "INSERT INTO users (staff_code, full_name, phone, email, password_hash, role, approval_status, is_online, phone_verified, id_number, license_number, license_class, license_expiry, license_status, operating_area, vehicle_info) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, user.getStaffCode());
                ps.setString(2, user.getFullName());
                ps.setString(3, user.getPhone());
                ps.setString(4, user.getEmail());
                ps.setString(5, user.getPasswordHash());
                ps.setString(6, user.getRole());
                ps.setString(7, user.getApprovalStatus());
                ps.setInt(8, user.isOnline() ? 1 : 0);
                ps.setInt(9, user.isPhoneVerified() ? 1 : 0);
                ps.setString(10, user.getIdNumber());
                ps.setString(11, user.getLicenseNumber());
                ps.setString(12, user.getLicenseClass());
                ps.setString(13, user.getLicenseExpiry());
                ps.setString(14, user.getLicenseStatus() != null ? user.getLicenseStatus() : "UNVERIFIED");
                ps.setString(15, user.getOperatingArea());
                ps.setString(16, user.getVehicleInfo());
                ps.executeUpdate();
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) user.setId(keys.getInt(1));
                }
                try (PreparedStatement wps = conn.prepareStatement("INSERT IGNORE INTO wallets (user_id, available_balance) VALUES (?, 0)")) {
                    wps.setInt(1, user.getId());
                    wps.executeUpdate();
                }
            } catch (Exception ignored) {
            }
        } else {
            String updateSql = "UPDATE users SET full_name=?, email=?, role=?, approval_status=?, is_online=?, phone_verified=?, id_number=?, license_number=?, license_class=?, license_expiry=?, license_status=?, operating_area=?, vehicle_info=? WHERE id=?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setString(1, user.getFullName());
                ps.setString(2, user.getEmail());
                ps.setString(3, user.getRole());
                ps.setString(4, user.getApprovalStatus());
                ps.setInt(5, user.isOnline() ? 1 : 0);
                ps.setInt(6, user.isPhoneVerified() ? 1 : 0);
                ps.setString(7, user.getIdNumber());
                ps.setString(8, user.getLicenseNumber());
                ps.setString(9, user.getLicenseClass());
                ps.setString(10, user.getLicenseExpiry());
                ps.setString(11, user.getLicenseStatus());
                ps.setString(12, user.getOperatingArea());
                ps.setString(13, user.getVehicleInfo());
                ps.setInt(14, user.getId());
                ps.executeUpdate();
            } catch (Exception ignored) {
            }
        }
        return user;
    }

    public static String hashPassword(String rawPassword) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(("XANHDI_SALT_" + rawPassword).getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Lỗi mã hóa mật khẩu", e);
        }
    }
}