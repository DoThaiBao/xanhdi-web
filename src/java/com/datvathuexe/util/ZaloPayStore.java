package com.datvathuexe.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.Instant;
import java.time.LocalDateTime;

public class ZaloPayStore {

    private static volatile boolean tableReady = false;
    public static final int PENDING_TTL_SECONDS = 300; // 5 phút cho mỗi mã QR

    public static class ZaloPayTx {
        public long id;
        public String appTransId;
        public String zpTransToken;
        public String zpTransId;
        public int userId;
        public String bizType; // CHECKOUT, TOPUP, RIDE
        public long amount;
        public String description;
        public String orderUrl;
        public String qrCode;
        public String status;  // PENDING, VERIFIED_PAID, FINALIZING, COMPLETED, FAILED, EXPIRED, CANCELLED
        public Integer returnCode;
        public String returnMessage;

        public Integer carId;
        public LocalDateTime startTime;
        public LocalDateTime endTime;
        public String paymentPlan;
        public String deliveryMode;
        public String deliveryAddress;
        public String voucherCode;
        public long voucherDiscount;
        public String returnTo;

        public Integer driverId;
        public String tripType;
        public String pickupAddress;
        public String dropoffAddress;
        public Integer distanceKm;
        public String rideNote;

        public String businessRef;
        public String redirectUrl;
        public LocalDateTime createdAt;

        public long elapsedSeconds = 0L;
        public Instant fetchedAt = Instant.now();
    }

    public static synchronized void ensureTable() {
        if (tableReady) return;
        String ddl = "CREATE TABLE IF NOT EXISTS zalopay_transactions ("
                + "id BIGINT AUTO_INCREMENT PRIMARY KEY,"
                + "app_trans_id VARCHAR(64) NOT NULL UNIQUE,"
                + "zp_trans_token VARCHAR(128) NULL,"
                + "zp_trans_id VARCHAR(64) NULL,"
                + "user_id INT NOT NULL,"
                + "biz_type VARCHAR(20) NOT NULL,"
                + "amount BIGINT NOT NULL,"
                + "description VARCHAR(255) NOT NULL,"
                + "order_url TEXT NULL,"
                + "qr_code TEXT NULL,"
                + "status VARCHAR(24) NOT NULL DEFAULT 'PENDING',"
                + "return_code INT NULL,"
                + "return_message VARCHAR(255) NULL,"
                + "car_id INT NULL,"
                + "start_time DATETIME NULL,"
                + "end_time DATETIME NULL,"
                + "payment_plan VARCHAR(20) NULL,"
                + "delivery_mode VARCHAR(30) NULL,"
                + "delivery_address VARCHAR(255) NULL,"
                + "voucher_code VARCHAR(50) NULL,"
                + "voucher_discount BIGINT NOT NULL DEFAULT 0,"
                + "return_to VARCHAR(50) NULL,"
                + "driver_id INT NULL,"
                + "trip_type VARCHAR(20) NULL,"
                + "pickup_address VARCHAR(255) NULL,"
                + "dropoff_address VARCHAR(255) NULL,"
                + "distance_km INT NULL,"
                + "ride_note VARCHAR(255) NULL,"
                + "business_ref VARCHAR(64) NULL,"
                + "redirect_url VARCHAR(255) NULL,"
                + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                + "paid_at DATETIME NULL,"
                + "completed_at DATETIME NULL,"
                + "INDEX idx_zlp_user_status (user_id, status),"
                + "INDEX idx_zlp_trans (app_trans_id)"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";

        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(ddl);
            tableReady = true;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.ensureTable] " + e.getMessage());
        }
    }

    /** Chỉ gọi khi user bấm tạo đơn mới để dọn dẹp các phiên cũ quá hạn */
    public static void expireStalePending(int userId) {
        ensureTable();
        String sql = "UPDATE zalopay_transactions "
                + "SET status = 'EXPIRED', return_code = 3, return_message = 'Mã QR ZaloPay đã hết hạn.' "
                + "WHERE user_id = ? AND status = 'PENDING' "
                + "AND TIMESTAMPDIFF(SECOND, created_at, CURRENT_TIMESTAMP()) >= ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, PENDING_TTL_SECONDS);
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.expireStalePending] " + e.getMessage());
        }
    }

    /** Tìm giao dịch dang dở bằng 1 câu SELECT duy nhất (không chạy UPDATE mỗi lần load trang) */
    public static ZaloPayTx findActiveByUser(int userId) {
        ensureTable();
        String sql = "SELECT *, TIMESTAMPDIFF(SECOND, created_at, CURRENT_TIMESTAMP()) AS elapsed_seconds "
                + "FROM zalopay_transactions "
                + "WHERE user_id = ? "
                + "AND (status = 'VERIFIED_PAID' "
                + "     OR (status = 'PENDING' AND TIMESTAMPDIFF(SECOND, created_at, CURRENT_TIMESTAMP()) < ?)) "
                + "ORDER BY FIELD(status, 'VERIFIED_PAID', 'PENDING'), id DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, PENDING_TTL_SECONDS);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.findActiveByUser] " + e.getMessage());
        }
        return null;
    }

    public static boolean cancelPending(String appTransId, int userId) {
        if (appTransId == null || appTransId.trim().isEmpty()) return false;
        String sql = "UPDATE zalopay_transactions "
                + "SET status = 'CANCELLED', return_message = 'Người dùng đã hủy phiên thanh toán.' "
                + "WHERE app_trans_id = ? AND user_id = ? AND status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, appTransId.trim());
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.cancelPending] " + e.getMessage());
            return false;
        }
    }

    public static boolean insertPending(ZaloPayTx tx) {
        if (tx == null || tx.appTransId == null || tx.appTransId.trim().isEmpty()) return false;
        ensureTable();
        expireStalePending(tx.userId);
        String sql = "INSERT INTO zalopay_transactions ("
                + "app_trans_id, zp_trans_token, user_id, biz_type, amount, description, "
                + "order_url, qr_code, status, car_id, start_time, end_time, payment_plan, "
                + "delivery_mode, delivery_address, voucher_code, voucher_discount, return_to, "
                + "driver_id, trip_type, pickup_address, dropoff_address, distance_km, ride_note, created_at"
                + ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tx.appTransId.trim());
            ps.setString(2, tx.zpTransToken);
            ps.setInt(3, tx.userId);
            ps.setString(4, tx.bizType);
            ps.setLong(5, tx.amount);
            ps.setString(6, tx.description);
            ps.setString(7, tx.orderUrl);
            ps.setString(8, tx.qrCode);
            if (tx.carId != null) ps.setInt(9, tx.carId); else ps.setNull(9, Types.INTEGER);
            if (tx.startTime != null) ps.setTimestamp(10, Timestamp.valueOf(tx.startTime)); else ps.setNull(10, Types.TIMESTAMP);
            if (tx.endTime != null) ps.setTimestamp(11, Timestamp.valueOf(tx.endTime)); else ps.setNull(11, Types.TIMESTAMP);
            ps.setString(12, tx.paymentPlan);
            ps.setString(13, tx.deliveryMode);
            ps.setString(14, tx.deliveryAddress);
            ps.setString(15, tx.voucherCode);
            ps.setLong(16, tx.voucherDiscount);
            ps.setString(17, tx.returnTo);
            if (tx.driverId != null) ps.setInt(18, tx.driverId); else ps.setNull(18, Types.INTEGER);
            ps.setString(19, tx.tripType);
            ps.setString(20, tx.pickupAddress);
            ps.setString(21, tx.dropoffAddress);
            if (tx.distanceKm != null) ps.setInt(22, tx.distanceKm); else ps.setNull(22, Types.INTEGER);
            ps.setString(23, tx.rideNote);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.insertPending] " + e.getMessage());
            return false;
        }
    }

    public static ZaloPayTx findByAppTransId(String appTransId) {
        if (appTransId == null || appTransId.trim().isEmpty()) return null;
        ensureTable();
        String sql = "SELECT *, TIMESTAMPDIFF(SECOND, created_at, CURRENT_TIMESTAMP()) AS elapsed_seconds "
                + "FROM zalopay_transactions WHERE app_trans_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, appTransId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.findByAppTransId] " + e.getMessage());
        }
        return null;
    }

    public static boolean markVerifiedPaid(String appTransId, String zpTransId, int returnCode, String message) {
        if (appTransId == null || appTransId.trim().isEmpty()) return false;
        String sql = "UPDATE zalopay_transactions "
                + "SET status = 'VERIFIED_PAID', zp_trans_id = ?, return_code = ?, return_message = ?, paid_at = CURRENT_TIMESTAMP() "
                + "WHERE app_trans_id = ? AND status IN ('PENDING', 'EXPIRED')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, zpTransId);
            ps.setInt(2, returnCode);
            ps.setString(3, message);
            ps.setString(4, appTransId.trim());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.markVerifiedPaid] " + e.getMessage());
            return false;
        }
    }

    public static boolean markFailedOrExpired(String appTransId, String nextStatus, int returnCode, String message) {
        if (appTransId == null || appTransId.trim().isEmpty()) return false;
        String sql = "UPDATE zalopay_transactions "
                + "SET status = ?, return_code = ?, return_message = ? "
                + "WHERE app_trans_id = ? AND status IN ('PENDING', 'VERIFIED_PAID')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nextStatus);
            ps.setInt(2, returnCode);
            ps.setString(3, message);
            ps.setString(4, appTransId.trim());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.markFailedOrExpired] " + e.getMessage());
            return false;
        }
    }

    public static boolean claimForFinalization(String appTransId, int userId) {
        if (appTransId == null || appTransId.trim().isEmpty()) return false;
        String sql = "UPDATE zalopay_transactions SET status = 'FINALIZING' "
                + "WHERE app_trans_id = ? AND user_id = ? AND status = 'VERIFIED_PAID'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, appTransId.trim());
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.claimForFinalization] " + e.getMessage());
            return false;
        }
    }

    public static void revertClaimToVerified(String appTransId) {
        if (appTransId == null || appTransId.trim().isEmpty()) return;
        String sql = "UPDATE zalopay_transactions SET status = 'VERIFIED_PAID' "
                + "WHERE app_trans_id = ? AND status = 'FINALIZING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, appTransId.trim());
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
    }

    public static boolean markCompleted(String appTransId, String businessRef, String redirectUrl) {
        if (appTransId == null || appTransId.trim().isEmpty()) return false;
        String sql = "UPDATE zalopay_transactions "
                + "SET status = 'COMPLETED', business_ref = ?, redirect_url = ?, completed_at = CURRENT_TIMESTAMP() "
                + "WHERE app_trans_id = ? AND status = 'FINALIZING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, businessRef);
            ps.setString(2, redirectUrl);
            ps.setString(3, appTransId.trim());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[ZaloPayStore.markCompleted] " + e.getMessage());
            return false;
        }
    }

    private static ZaloPayTx mapRow(ResultSet rs) throws Exception {
        ZaloPayTx t = new ZaloPayTx();
        t.id = rs.getLong("id");
        t.appTransId = rs.getString("app_trans_id");
        t.zpTransToken = rs.getString("zp_trans_token");
        t.zpTransId = rs.getString("zp_trans_id");
        t.userId = rs.getInt("user_id");
        t.bizType = rs.getString("biz_type");
        t.amount = rs.getLong("amount");
        t.description = rs.getString("description");
        t.orderUrl = rs.getString("order_url");
        t.qrCode = rs.getString("qr_code");
        t.status = rs.getString("status");

        int rc = rs.getInt("return_code");
        t.returnCode = rs.wasNull() ? null : rc;
        t.returnMessage = rs.getString("return_message");

        int cid = rs.getInt("car_id");
        t.carId = rs.wasNull() ? null : cid;

        Timestamp st = rs.getTimestamp("start_time");
        if (st != null) t.startTime = st.toLocalDateTime();
        Timestamp et = rs.getTimestamp("end_time");
        if (et != null) t.endTime = et.toLocalDateTime();

        t.paymentPlan = rs.getString("payment_plan");
        t.deliveryMode = rs.getString("delivery_mode");
        t.deliveryAddress = rs.getString("delivery_address");
        t.voucherCode = rs.getString("voucher_code");
        t.voucherDiscount = rs.getLong("voucher_discount");
        t.returnTo = rs.getString("return_to");

        int did = rs.getInt("driver_id");
        t.driverId = rs.wasNull() ? null : did;
        t.tripType = rs.getString("trip_type");
        t.pickupAddress = rs.getString("pickup_address");
        t.dropoffAddress = rs.getString("dropoff_address");
        int dkm = rs.getInt("distance_km");
        t.distanceKm = rs.wasNull() ? null : dkm;
        t.rideNote = rs.getString("ride_note");

        t.businessRef = rs.getString("business_ref");
        t.redirectUrl = rs.getString("redirect_url");
        Timestamp ct = rs.getTimestamp("created_at");
        if (ct != null) t.createdAt = ct.toLocalDateTime();

        long elapsed = rs.getLong("elapsed_seconds");
        t.elapsedSeconds = rs.wasNull() ? 0L : Math.max(0L, elapsed);
        t.fetchedAt = Instant.now();
        return t;
    }
}