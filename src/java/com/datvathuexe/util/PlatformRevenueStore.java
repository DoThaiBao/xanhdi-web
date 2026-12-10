package com.datvathuexe.util;

import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class PlatformRevenueStore {

    private static volatile boolean tableReady = false;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy");

    public static class RevenueRecord {
        private long id;
        private String orderCode;
        private String serviceType;     // RENTAL | RIDE
        private int partnerId;
        private long grossAmount;       // Tổng giá trị đơn (GMV)
        private long platformFee;       // Phí sàn 10% đã cộng quỹ
        private long voucherSubsidy;    // Trợ giá Voucher của XanhDi
        private long netRevenue;        // Thực thu sàn = platformFee - voucherSubsidy
        private String settlementType;  // ESCROW_24H | CASH_DEDUCT
        private String settledAtText;

        public long getId() { return id; }
        public String getOrderCode() { return orderCode; }
        public String getServiceType() { return serviceType; }
        public String getServiceLabel() { return "RIDE".equals(serviceType) ? "Xe có tài xế" : "Thuê xe tự lái"; }
        public int getPartnerId() { return partnerId; }
        public long getGrossAmount() { return grossAmount; }
        public long getPlatformFee() { return platformFee; }
        public long getVoucherSubsidy() { return voucherSubsidy; }
        public long getNetRevenue() { return netRevenue; }
        public String getSettlementType() { return settlementType; }
        public String getSettlementLabel() {
            return "CASH_DEDUCT".equals(settlementType) ? "Khấu trừ đơn tiền mặt" : "Giải ngân sau 24h";
        }
        public String getSettledAtText() { return settledAtText; }
    }

    public static class RevenueSummary {
        private long totalSettledOrders;
        private long totalSettledGmv;
        private long totalSettledFee;
        private long totalSettledVoucher;
        private long totalSettledNet;

        private long todayFee;
        private long todayNet;
        private long monthFee;
        private long monthNet;

        private long rentalSettledFee;
        private long rideSettledFee;
        private long pendingHoldFee;    // Phí sàn của các đơn đang tạm giữ (chưa hết 24h)
        private int pendingHoldCount;

        public long getTotalSettledOrders() { return totalSettledOrders; }
        public long getTotalSettledGmv() { return totalSettledGmv; }
        public long getTotalSettledFee() { return totalSettledFee; }
        public long getTotalSettledVoucher() { return totalSettledVoucher; }
        public long getTotalSettledNet() { return totalSettledNet; }
        public long getTodayFee() { return todayFee; }
        public long getTodayNet() { return todayNet; }
        public long getMonthFee() { return monthFee; }
        public long getMonthNet() { return monthNet; }
        public long getRentalSettledFee() { return rentalSettledFee; }
        public long getRideSettledFee() { return rideSettledFee; }
        public long getPendingHoldFee() { return pendingHoldFee; }
        public int getPendingHoldCount() { return pendingHoldCount; }
    }

    public static synchronized void ensureTable() {
        if (tableReady) return;
        String ddl = "CREATE TABLE IF NOT EXISTS platform_revenue_ledger ("
                + "id BIGINT AUTO_INCREMENT PRIMARY KEY,"
                + "order_code VARCHAR(64) NOT NULL UNIQUE,"
                + "service_type VARCHAR(20) NOT NULL,"
                + "partner_id INT NOT NULL DEFAULT 0,"
                + "gross_amount BIGINT NOT NULL DEFAULT 0,"
                + "platform_fee BIGINT NOT NULL DEFAULT 0,"
                + "voucher_subsidy BIGINT NOT NULL DEFAULT 0,"
                + "net_revenue BIGINT NOT NULL DEFAULT 0,"
                + "settlement_type VARCHAR(24) NOT NULL DEFAULT 'ESCROW_24H',"
                + "settled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                + "INDEX idx_prl_settled (settled_at),"
                + "INDEX idx_prl_service (service_type)"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(ddl);
            tableReady = true;
        } catch (Exception e) {
            System.err.println("[PlatformRevenueStore.ensureTable] " + e.getMessage());
        }
    }

    /**
     * Ghi nhận phí sàn chính thức vào quỹ doanh thu khi 1 đơn hết tạm giữ 24h hoặc khấu trừ phí đơn tiền mặt.
     * Dùng INSERT IGNORE với UNIQUE(order_code) để tuyệt đối không cộng trùng 2 lần.
     */
    public static void recordSettlement(Connection conn, String orderCode, int partnerId,
                                        long fallbackFee, String settlementType) {
        if (orderCode == null || orderCode.trim().isEmpty()) return;
        ensureTable();
        String code = orderCode.trim();

        String serviceType = "RENTAL";
        long gross = 0L;
        long fee = Math.max(0L, fallbackFee);
        long voucher = 0L;

        // 1. Tra cứu đơn Thuê xe tự lái
        RentalOrder ro = RentalStore.findByCode(code);
        if (ro != null) {
            serviceType = "RENTAL";
            gross = ro.getTotalAmount();
            fee = ro.getPlatformFee();
            voucher = ro.getVoucherDiscount();
        } else {
            // 2. Tra cứu chuyến Đặt xe có tài xế
            for (RideBooking rb : RideStore.getAllRides()) {
                if (code.equals(rb.getRideCode())) {
                    serviceType = "RIDE";
                    gross = rb.getTotalFare();
                    fee = rb.getPlatformFee();
                    voucher = rb.getVoucherDiscount();
                    break;
                }
            }
        }

        if (fee <= 0 && gross <= 0) return;
        long net = fee - voucher;

        String sql = "INSERT IGNORE INTO platform_revenue_ledger "
                + "(order_code, service_type, partner_id, gross_amount, platform_fee, voucher_subsidy, net_revenue, settlement_type) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code);
            ps.setString(2, serviceType);
            ps.setInt(3, partnerId);
            ps.setLong(4, gross);
            ps.setLong(5, fee);
            ps.setLong(6, voucher);
            ps.setLong(7, net);
            ps.setString(8, settlementType != null ? settlementType : "ESCROW_24H");
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("[PlatformRevenueStore.recordSettlement] " + e.getMessage());
        }
    }

    /** Tổng hợp số liệu doanh thu thực nhận (đã qua 24h) + phí sàn đang tạm giữ cho Admin & Operator */
    public static RevenueSummary getSummary() {
        ensureTable();
        RevenueSummary s = new RevenueSummary();

        String sqlAll = "SELECT "
                + "COUNT(*) AS cnt, "
                + "COALESCE(SUM(gross_amount), 0) AS gmv, "
                + "COALESCE(SUM(platform_fee), 0) AS fee, "
                + "COALESCE(SUM(voucher_subsidy), 0) AS voucher, "
                + "COALESCE(SUM(net_revenue), 0) AS net, "
                + "COALESCE(SUM(CASE WHEN DATE(settled_at) = CURDATE() THEN platform_fee ELSE 0 END), 0) AS today_fee, "
                + "COALESCE(SUM(CASE WHEN DATE(settled_at) = CURDATE() THEN net_revenue ELSE 0 END), 0) AS today_net, "
                + "COALESCE(SUM(CASE WHEN YEAR(settled_at) = YEAR(CURDATE()) AND MONTH(settled_at) = MONTH(CURDATE()) THEN platform_fee ELSE 0 END), 0) AS month_fee, "
                + "COALESCE(SUM(CASE WHEN YEAR(settled_at) = YEAR(CURDATE()) AND MONTH(settled_at) = MONTH(CURDATE()) THEN net_revenue ELSE 0 END), 0) AS month_net, "
                + "COALESCE(SUM(CASE WHEN service_type = 'RENTAL' THEN platform_fee ELSE 0 END), 0) AS rental_fee, "
                + "COALESCE(SUM(CASE WHEN service_type = 'RIDE' THEN platform_fee ELSE 0 END), 0) AS ride_fee "
                + "FROM platform_revenue_ledger";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlAll);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                s.totalSettledOrders = rs.getLong("cnt");
                s.totalSettledGmv = rs.getLong("gmv");
                s.totalSettledFee = rs.getLong("fee");
                s.totalSettledVoucher = rs.getLong("voucher");
                s.totalSettledNet = rs.getLong("net");
                s.todayFee = rs.getLong("today_fee");
                s.todayNet = rs.getLong("today_net");
                s.monthFee = rs.getLong("month_fee");
                s.monthNet = rs.getLong("month_net");
                s.rentalSettledFee = rs.getLong("rental_fee");
                s.rideSettledFee = rs.getLong("ride_fee");
            }
        } catch (Exception e) {
            System.err.println("[PlatformRevenueStore.getSummary] " + e.getMessage());
        }

        // Tính phần phí sàn đang nằm chờ trong các khoản tạm giữ (TRIP_IN_PROGRESS / HOLDING_24H)
        String sqlPending = "SELECT DISTINCT order_code FROM wallet_escrow_holds WHERE status IN ('TRIP_IN_PROGRESS', 'HOLDING_24H')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlPending);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String code = rs.getString("order_code");
                if (code == null) continue;
                s.pendingHoldCount++;
                RentalOrder ro = RentalStore.findByCode(code);
                if (ro != null) {
                    s.pendingHoldFee += ro.getPlatformFee();
                } else {
                    for (RideBooking rb : RideStore.getAllRides()) {
                        if (code.equals(rb.getRideCode())) {
                            s.pendingHoldFee += rb.getPlatformFee();
                            break;
                        }
                    }
                }
            }
        } catch (Exception ignored) {
        }

        return s;
    }

    /** Lấy danh sách các lần quyết toán phí sàn gần nhất để hiển thị bảng sổ cái */
    public static List<RevenueRecord> getRecentLedger(int limit) {
        ensureTable();
        List<RevenueRecord> list = new ArrayList<>();
        String sql = "SELECT * FROM platform_revenue_ledger ORDER BY settled_at DESC, id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(1, limit));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RevenueRecord r = new RevenueRecord();
                    r.id = rs.getLong("id");
                    r.orderCode = rs.getString("order_code");
                    r.serviceType = rs.getString("service_type");
                    r.partnerId = rs.getInt("partner_id");
                    r.grossAmount = rs.getLong("gross_amount");
                    r.platformFee = rs.getLong("platform_fee");
                    r.voucherSubsidy = rs.getLong("voucher_subsidy");
                    r.netRevenue = rs.getLong("net_revenue");
                    r.settlementType = rs.getString("settlement_type");
                    Timestamp ts = rs.getTimestamp("settled_at");
                    r.settledAtText = ts != null ? ts.toLocalDateTime().format(FMT) : "";
                    list.add(r);
                }
            }
        } catch (Exception e) {
            System.err.println("[PlatformRevenueStore.getRecentLedger] " + e.getMessage());
        }
        return list;
    }
}