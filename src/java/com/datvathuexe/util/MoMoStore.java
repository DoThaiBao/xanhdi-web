package com.datvathuexe.util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDateTime;

public class MoMoStore {

    private static volatile boolean tableReady = false;

    public static class MoMoTx {
        public long id;
        public String momoOrderId;
        public String momoRequestId;
        public String momoTransId;
        public int userId;
        public String bizType; // CHECKOUT, TOPUP, RIDE
        public long amount;
        public String orderInfo;
        public String payUrl;
        public String qrCodeUrl;
        public String status;  // PENDING, VERIFIED_PAID, FINALIZING, COMPLETED, FAILED, EXPIRED
        public Integer resultCode;
        public String resultMessage;

        // Dữ liệu thuê xe tự lái
        public Integer carId;
        public LocalDateTime startTime;
        public LocalDateTime endTime;
        public String paymentPlan;
        public String deliveryMode;
        public String deliveryAddress;
        public String voucherCode;
        public long voucherDiscount;
        public String returnTo;

        // Dữ liệu đặt xe có tài xế
        public Integer driverId;
        public String tripType;
        public String pickupAddress;
        public String dropoffAddress;
        public Integer distanceKm;
        public String rideNote;

        public String businessRef;
        public String redirectUrl;
        public LocalDateTime createdAt;
    }

    public static void ensureTable() {
        if (tableReady) return;
        String ddl = "CREATE TABLE IF NOT EXISTS momo_transactions ("
                + "id BIGINT AUTO_INCREMENT PRIMARY KEY,"
                + "momo_order_id VARCHAR(64) NOT NULL UNIQUE,"
                + "momo_request_id VARCHAR(64) NOT NULL,"
                + "momo_trans_id VARCHAR(64) NULL,"
                + "user_id INT NOT NULL,"
                + "biz_type VARCHAR(20) NOT NULL,"
                + "amount BIGINT NOT NULL,"
                + "order_info VARCHAR(255) NOT NULL,"
                + "pay_url TEXT NULL,"
                + "qr_code_url TEXT NULL,"
                + "status VARCHAR(24) NOT NULL DEFAULT 'PENDING',"
                + "result_code INT NULL,"
                + "result_message VARCHAR(255) NULL,"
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
                + "completed_at DATETIME NULL"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";

        String[] alters = {
            "ALTER TABLE momo_transactions ADD COLUMN driver_id INT NULL",
            "ALTER TABLE momo_transactions ADD COLUMN trip_type VARCHAR(20) NULL",
            "ALTER TABLE momo_transactions ADD COLUMN pickup_address VARCHAR(255) NULL",
            "ALTER TABLE momo_transactions ADD COLUMN dropoff_address VARCHAR(255) NULL",
            "ALTER TABLE momo_transactions ADD COLUMN distance_km INT NULL",
            "ALTER TABLE momo_transactions ADD COLUMN ride_note VARCHAR(255) NULL"
        };

        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(ddl);
            for (String alt : alters) {
                try { st.execute(alt); } catch (Exception ignored) {}
            }
            tableReady = true;
        } catch (Exception e) {
            System.err.println("[MoMoStore.ensureTable] " + e.getMessage());
        }
    }

    public static boolean insertPending(MoMoTx tx) {
        ensureTable();
        String sql = "INSERT INTO momo_transactions ("
                + "momo_order_id, momo_request_id, user_id, biz_type, amount, order_info, "
                + "pay_url, qr_code_url, status, car_id, start_time, end_time, payment_plan, "
                + "delivery_mode, delivery_address, voucher_code, voucher_discount, return_to, "
                + "driver_id, trip_type, pickup_address, dropoff_address, distance_km, ride_note"
                + ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tx.momoOrderId);
            ps.setString(2, tx.momoRequestId);
            ps.setInt(3, tx.userId);
            ps.setString(4, tx.bizType);
            ps.setLong(5, tx.amount);
            ps.setString(6, tx.orderInfo);
            ps.setString(7, tx.payUrl);
            ps.setString(8, tx.qrCodeUrl);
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
            System.err.println("[MoMoStore.insertPending] " + e.getMessage());
            return false;
        }
    }

    public static MoMoTx findByOrderId(String momoOrderId) {
        ensureTable();
        if (momoOrderId == null || momoOrderId.trim().isEmpty()) return null;
        String sql = "SELECT * FROM momo_transactions WHERE momo_order_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, momoOrderId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            System.err.println("[MoMoStore.findByOrderId] " + e.getMessage());
        }
        return null;
    }

    public static boolean markVerifiedPaid(String momoOrderId, String momoTransId, int resultCode, String message) {
        String sql = "UPDATE momo_transactions "
                + "SET status = 'VERIFIED_PAID', momo_trans_id = ?, result_code = ?, result_message = ?, paid_at = NOW() "
                + "WHERE momo_order_id = ? AND status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, momoTransId);
            ps.setInt(2, resultCode);
            ps.setString(3, message);
            ps.setString(4, momoOrderId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[MoMoStore.markVerifiedPaid] " + e.getMessage());
            return false;
        }
    }

    public static boolean markFailedOrExpired(String momoOrderId, String nextStatus, int resultCode, String message) {
        String sql = "UPDATE momo_transactions "
                + "SET status = ?, result_code = ?, result_message = ? "
                + "WHERE momo_order_id = ? AND status = 'PENDING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, nextStatus);
            ps.setInt(2, resultCode);
            ps.setString(3, message);
            ps.setString(4, momoOrderId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[MoMoStore.markFailedOrExpired] " + e.getMessage());
            return false;
        }
    }

    public static boolean claimForFinalization(String momoOrderId, int userId) {
        String sql = "UPDATE momo_transactions SET status = 'FINALIZING' "
                + "WHERE momo_order_id = ? AND user_id = ? AND status = 'VERIFIED_PAID'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, momoOrderId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[MoMoStore.claimForFinalization] " + e.getMessage());
            return false;
        }
    }

    public static void revertClaimToVerified(String momoOrderId) {
        String sql = "UPDATE momo_transactions SET status = 'VERIFIED_PAID' "
                + "WHERE momo_order_id = ? AND status = 'FINALIZING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, momoOrderId);
            ps.executeUpdate();
        } catch (Exception ignored) {}
    }

    public static boolean markCompleted(String momoOrderId, String businessRef, String redirectUrl) {
        String sql = "UPDATE momo_transactions "
                + "SET status = 'COMPLETED', business_ref = ?, redirect_url = ?, completed_at = NOW() "
                + "WHERE momo_order_id = ? AND status = 'FINALIZING'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, businessRef);
            ps.setString(2, redirectUrl);
            ps.setString(3, momoOrderId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[MoMoStore.markCompleted] " + e.getMessage());
            return false;
        }
    }

    private static MoMoTx mapRow(ResultSet rs) throws Exception {
        MoMoTx t = new MoMoTx();
        t.id = rs.getLong("id");
        t.momoOrderId = rs.getString("momo_order_id");
        t.momoRequestId = rs.getString("momo_request_id");
        t.momoTransId = rs.getString("momo_trans_id");
        t.userId = rs.getInt("user_id");
        t.bizType = rs.getString("biz_type");
        t.amount = rs.getLong("amount");
        t.orderInfo = rs.getString("order_info");
        t.payUrl = rs.getString("pay_url");
        t.qrCodeUrl = rs.getString("qr_code_url");
        t.status = rs.getString("status");
        int rc = rs.getInt("result_code");
        t.resultCode = rs.wasNull() ? null : rc;
        t.resultMessage = rs.getString("result_message");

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
        return t;
    }
}