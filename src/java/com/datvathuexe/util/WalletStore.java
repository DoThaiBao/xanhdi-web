package com.datvathuexe.util;

import com.datvathuexe.model.WalletTransaction;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

public class WalletStore {

    public static class EscrowHold {
        private String holdId;
        private int ownerId;
        private String orderCode;
        private long amount;
        private String status; // TRIP_IN_PROGRESS, HOLDING_24H, RELEASED, CANCELLED
        private LocalDateTime unlockAt;
        private String description;

        public String getHoldId() { return holdId; }
        public int getOwnerId() { return ownerId; }
        public String getOrderCode() { return orderCode; }
        public long getAmount() { return amount; }
        public String getStatus() { return status; }
        public LocalDateTime getUnlockAt() { return unlockAt; }
        public String getDescription() { return description; }

        public String getUnlockAtFormatted() {
            return unlockAt == null ? "Chờ hoàn tất chuyến"
                    : unlockAt.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
        }

        public String getStatusLabel() {
            if ("TRIP_IN_PROGRESS".equals(status)) return "Đang giữ theo chuyến";
            if ("HOLDING_24H".equals(status)) return "Đang khóa an toàn 24h";
            if ("RELEASED".equals(status)) return "Đã về ví chính";
            return "Đã hủy";
        }

        public String getHoldLocation() {
            if ("TRIP_IN_PROGRESS".equals(status)) {
                return "Quỹ tạm giữ chuyến đi XanhDi (Chưa cộng vào Ví chính)";
            }
            if ("HOLDING_24H".equals(status)) {
                return "Quỹ khóa an toàn 24h XanhDi (Chưa cộng vào Ví chính)";
            }
            if ("RELEASED".equals(status)) {
                return "Đã giải ngân về Ví chính khả dụng";
            }
            return "Đã hủy tạm giữ";
        }

        public String getRemainingTimeText() {
            if ("TRIP_IN_PROGRESS".equals(status)) {
                return "Chờ hoàn tất chuyến để bắt đầu tính 24h";
            }
            if ("HOLDING_24H".equals(status) && unlockAt != null) {
                long mins = Duration.between(LocalDateTime.now(), unlockAt).toMinutes();
                if (mins <= 0) return "Sẵn sàng giải ngân về ví chính";
                long hours = mins / 60;
                long remMins = mins % 60;
                return "Còn " + hours + " giờ " + remMins + " phút nữa về ví chính";
            }
            return "Đã xử lý";
        }
    }

    private static final AtomicInteger TX_SEQ = new AtomicInteger(1000);
    private static final AtomicInteger HOLD_SEQ = new AtomicInteger(100);

    private static void ensureWalletRow(Connection conn, int userId) throws Exception {
        try (PreparedStatement ps = conn.prepareStatement("INSERT IGNORE INTO wallets (user_id, available_balance) VALUES (?, 0)")) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        }
    }

    private static long readAvailableDirect(Connection conn, int userId) throws Exception {
        ensureWalletRow(conn, userId);
        try (PreparedStatement ps = conn.prepareStatement("SELECT available_balance FROM wallets WHERE user_id = ?")) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getLong("available_balance");
            }
        }
        return 0L;
    }

    private static void writeAvailableDirect(Connection conn, int userId, long nextBalance) throws Exception {
        ensureWalletRow(conn, userId);
        try (PreparedStatement ps = conn.prepareStatement("UPDATE wallets SET available_balance = ? WHERE user_id = ?")) {
            ps.setLong(1, nextBalance);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    private static void recordTx(Connection conn, int userId, String type, long amount, long balanceAfter, String orderCode, String desc) throws Exception {
        String txCode = "TX-" + System.currentTimeMillis() + "-" + TX_SEQ.getAndIncrement();
        String sql = "INSERT INTO wallet_transactions (tx_code, user_id, type, amount, balance_after, order_code, description) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, txCode);
            ps.setInt(2, userId);
            ps.setString(3, type);
            ps.setLong(4, amount);
            ps.setLong(5, balanceAfter);
            ps.setString(6, orderCode);
            ps.setString(7, desc);
            ps.executeUpdate();
        }
    }

    public static synchronized void processMaturedHolds(int userId) {
        processMaturedInternal(userId);
    }

    /** Quét giải ngân 24h cho TOÀN BỘ hệ thống (dùng cho Scheduler chạy ngầm & trang Admin/Operator) */
    public static synchronized int processAllMaturedHolds() {
        return processMaturedInternal(null);
    }

    private static int processMaturedInternal(Integer onlyUserId) {
        PlatformRevenueStore.ensureTable();
        String selectSql = (onlyUserId != null)
                ? "SELECT hold_id, owner_id, order_code, amount FROM wallet_escrow_holds "
                  + "WHERE owner_id = ? AND status = 'HOLDING_24H' AND unlock_at IS NOT NULL AND unlock_at <= NOW()"
                : "SELECT hold_id, owner_id, order_code, amount FROM wallet_escrow_holds "
                  + "WHERE status = 'HOLDING_24H' AND unlock_at IS NOT NULL AND unlock_at <= NOW()";

        int settledCount = 0;
        try (Connection conn = DBConnection.getConnection()) {
            List<Object[]> matured = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
                if (onlyUserId != null) ps.setInt(1, onlyUserId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        matured.add(new Object[]{
                            rs.getString("hold_id"),
                            rs.getInt("owner_id"),
                            rs.getString("order_code"),
                            rs.getLong("amount")
                        });
                    }
                }
            }

            for (Object[] row : matured) {
                String holdId = (String) row[0];
                int ownerId = (Integer) row[1];
                String orderCode = (String) row[2];
                long amt = (Long) row[3];

                try (PreparedStatement ups = conn.prepareStatement(
                        "UPDATE wallet_escrow_holds SET status = 'RELEASED' WHERE hold_id = ? AND status = 'HOLDING_24H'")) {
                    ups.setString(1, holdId);
                    if (ups.executeUpdate() > 0) {
                        // 1. Cộng tiền thực nhận vào Ví chính của Chủ xe / Tài xế
                        long nextAvail = readAvailableDirect(conn, ownerId) + amt;
                        writeAvailableDirect(conn, ownerId, nextAvail);
                        recordTx(conn, ownerId, "ESCROW_RELEASE", amt, nextAvail, orderCode,
                                "Giải ngân tự động sau 24h an toàn cho đơn #" + orderCode);

                        // 2. Chính thức cộng phí sàn 10% vào Quỹ Doanh thu Sàn (hiển thị trên Admin & Operator)
                        PlatformRevenueStore.recordSettlement(conn, orderCode, ownerId, 0L, "ESCROW_24H");

                        NotificationStore.push(
                                ownerId,
                                "Tiền đơn #" + orderCode + " đã về ví chính",
                                "Đã hết thời gian giữ an toàn 24h. Số tiền +" + String.format("%,d", amt)
                                        + "đ đã cộng vào số dư khả dụng và có thể rút.",
                                "/wallet"
                        );
                        settledCount++;
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("[WalletStore.processMaturedInternal] " + e.getMessage());
        }
        return settledCount;
    }

    public static long getAvailableBalance(int userId) {
        processMaturedHolds(userId);
        try (Connection conn = DBConnection.getConnection()) {
            return readAvailableDirect(conn, userId);
        } catch (Exception e) {
            return 0L;
        }
    }

    public static long getPendingBalance(int userId) {
        processMaturedHolds(userId);
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM wallet_escrow_holds WHERE owner_id = ? AND status IN ('TRIP_IN_PROGRESS', 'HOLDING_24H')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getLong(1);
            }
        } catch (Exception ignored) {
        }
        return 0L;
    }

    public static List<EscrowHold> getActiveHolds(int userId) {
        processMaturedHolds(userId);
        List<EscrowHold> active = new ArrayList<>();
        String sql = "SELECT hold_id, owner_id, order_code, amount, status, unlock_at, description FROM wallet_escrow_holds WHERE owner_id = ? AND status IN ('TRIP_IN_PROGRESS', 'HOLDING_24H') ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    EscrowHold h = new EscrowHold();
                    h.holdId = rs.getString("hold_id");
                    h.ownerId = rs.getInt("owner_id");
                    h.orderCode = rs.getString("order_code");
                    h.amount = rs.getLong("amount");
                    h.status = rs.getString("status");
                    Timestamp ts = rs.getTimestamp("unlock_at");
                    h.unlockAt = ts != null ? ts.toLocalDateTime() : null;
                    h.description = rs.getString("description");
                    active.add(h);
                }
            }
        } catch (Exception ignored) {
        }
        return active;
    }

    public static List<WalletTransaction> getTransactions(int userId) {
        processMaturedHolds(userId);
        List<WalletTransaction> list = new ArrayList<>();
        String sql = "SELECT tx_code, user_id, type, amount, balance_after, order_code, description, created_at FROM wallet_transactions WHERE user_id = ? ORDER BY created_at DESC LIMIT 50";
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    WalletTransaction tx = new WalletTransaction();
                    tx.setTxCode(rs.getString("tx_code"));
                    tx.setUserId(rs.getInt("user_id"));
                    tx.setType(rs.getString("type"));
                    tx.setAmount(rs.getLong("amount"));
                    tx.setBalanceAfter(rs.getLong("balance_after"));
                    tx.setOrderCode(rs.getString("order_code"));
                    tx.setDescription(rs.getString("description"));
                    if (rs.getTimestamp("created_at") != null) {
                        tx.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime().format(fmt));
                    }
                    list.add(tx);
                }
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static synchronized boolean topUp(int userId, long amount, String note) {
        if (amount <= 0) return false;
        try (Connection conn = DBConnection.getConnection()) {
            long next = readAvailableDirect(conn, userId) + amount;
            writeAvailableDirect(conn, userId, next);
            recordTx(conn, userId, "TOPUP", amount, next, null, note);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public static synchronized boolean withdraw(int userId, long amount, String bankInfo) {
        if (amount <= 0) return false;
        try (Connection conn = DBConnection.getConnection()) {
            long cur = readAvailableDirect(conn, userId);
            if (cur < amount) return false;
            long next = cur - amount;
            writeAvailableDirect(conn, userId, next);
            recordTx(conn, userId, "WITHDRAW", -amount, next, null, "Rút về " + bankInfo);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public static synchronized boolean payFromWallet(int userId, long amount, String orderCode, String desc) {
        if (amount <= 0) return false;
        try (Connection conn = DBConnection.getConnection()) {
            long cur = readAvailableDirect(conn, userId);
            if (cur < amount) return false;
            long next = cur - amount;
            writeAvailableDirect(conn, userId, next);
            recordTx(conn, userId, "PAYMENT", -amount, next, orderCode, desc);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public static synchronized void refundToWallet(int userId, long amount, String orderCode, String desc) {
        if (amount <= 0) return;
        try (Connection conn = DBConnection.getConnection()) {
            long next = readAvailableDirect(conn, userId) + amount;
            writeAvailableDirect(conn, userId, next);
            recordTx(conn, userId, "REFUND", amount, next, orderCode, desc);
        } catch (Exception ignored) {
        }
    }

    public static synchronized void addTripEscrow(int ownerId, long amount, String orderCode, String desc) {
        if (amount <= 0) return;
        String holdId = "HOLD-" + System.currentTimeMillis() + "-" + HOLD_SEQ.getAndIncrement();
        String sql = "INSERT INTO wallet_escrow_holds (hold_id, owner_id, order_code, amount, status, unlock_at, description) VALUES (?, ?, ?, ?, 'TRIP_IN_PROGRESS', NULL, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, holdId);
                ps.setInt(2, ownerId);
                ps.setString(3, orderCode);
                ps.setLong(4, amount);
                ps.setString(5, desc);
                ps.executeUpdate();
            }
            recordTx(conn, ownerId, "ESCROW_IN", amount, readAvailableDirect(conn, ownerId), orderCode, desc);
        } catch (Exception ignored) {
        }
    }

    public static synchronized void schedule24hRelease(int ownerId, String orderCode, long releaseAmount, String desc) {
        cancelOrderEscrow(ownerId, orderCode);
        if (releaseAmount <= 0) return;
        LocalDateTime unlock = LocalDateTime.now().plusHours(24);
        String holdId = "HOLD-" + System.currentTimeMillis() + "-" + HOLD_SEQ.getAndIncrement();
        String sql = "INSERT INTO wallet_escrow_holds (hold_id, owner_id, order_code, amount, status, unlock_at, description) VALUES (?, ?, ?, ?, 'HOLDING_24H', ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, holdId);
                ps.setInt(2, ownerId);
                ps.setString(3, orderCode);
                ps.setLong(4, releaseAmount);
                ps.setTimestamp(5, Timestamp.valueOf(unlock));
                ps.setString(6, desc);
                ps.executeUpdate();
            }
            String formatted = unlock.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
            recordTx(conn, ownerId, "ESCROW_IN", releaseAmount, readAvailableDirect(conn, ownerId), orderCode,
                    desc + " (Mở khóa lúc " + formatted + ")");
        } catch (Exception ignored) {
        }
    }

    public static synchronized void cancelOrderEscrow(int ownerId, String orderCode) {
        String sql = "UPDATE wallet_escrow_holds SET status = 'CANCELLED' WHERE owner_id = ? AND order_code = ? AND status IN ('TRIP_IN_PROGRESS', 'HOLDING_24H')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            ps.setString(2, orderCode);
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
    }

    public static synchronized void deductPlatformFee(int ownerId, long fee, String orderCode, String desc) {
        if (fee <= 0) return;
        try (Connection conn = DBConnection.getConnection()) {
            long nextAvail = readAvailableDirect(conn, ownerId) - fee;
            writeAvailableDirect(conn, ownerId, nextAvail);
            recordTx(conn, ownerId, "PLATFORM_FEE", -fee, nextAvail, orderCode, desc);
            // Ghi nhận phí sàn ngay cho đơn thu tiền mặt trực tiếp
            PlatformRevenueStore.recordSettlement(conn, orderCode, ownerId, fee, "CASH_DEDUCT");
        } catch (Exception ignored) {
        }
    }

    public static synchronized void fastForward24hForDemo(int userId) {
        String sql = "UPDATE wallet_escrow_holds SET unlock_at = DATE_SUB(NOW(), INTERVAL 1 SECOND) WHERE owner_id = ? AND status = 'HOLDING_24H'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
        processMaturedHolds(userId);
    }

    /** Nút test nhanh qua 24h cho toàn hệ thống (dùng trên Admin / Operator) */
    public static synchronized int fastForwardAll24hForDemo() {
        String sql = "UPDATE wallet_escrow_holds SET unlock_at = DATE_SUB(NOW(), INTERVAL 1 SECOND) WHERE status = 'HOLDING_24H'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.executeUpdate();
        } catch (Exception ignored) {
        }
        return processAllMaturedHolds();
    }

    public static long getTotalSystemEscrow() {
        processAllMaturedHolds();
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM wallet_escrow_holds WHERE status IN ('TRIP_IN_PROGRESS', 'HOLDING_24H')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getLong(1);
        } catch (Exception ignored) {
        }
        return 0L;
    }

    public static long getTotalOwnerFeeDebt() {
        String sql = "SELECT COALESCE(SUM(ABS(available_balance)), 0) FROM wallets WHERE available_balance < 0";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getLong(1);
        } catch (Exception ignored) {
        }
        return 0L;
    }
}