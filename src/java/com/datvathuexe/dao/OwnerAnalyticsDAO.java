package com.datvathuexe.dao;

import com.datvathuexe.util.DBConnection;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class OwnerAnalyticsDAO {

    public static class PeriodRow {
        private final String label;
        private final int orderCount;
        private final int completedCount;
        private final long grossRevenue;
        private final long platformFee;
        private final long netRevenue;

        public PeriodRow(String label, int orderCount, int completedCount,
                         long grossRevenue, long platformFee, long netRevenue) {
            this.label = label;
            this.orderCount = orderCount;
            this.completedCount = completedCount;
            this.grossRevenue = grossRevenue;
            this.platformFee = platformFee;
            this.netRevenue = netRevenue;
        }

        public String getLabel() { return label; }
        public int getOrderCount() { return orderCount; }
        public int getCompletedCount() { return completedCount; }
        public long getGrossRevenue() { return grossRevenue; }
        public long getPlatformFee() { return platformFee; }
        public long getNetRevenue() { return netRevenue; }
    }

    public static class CarRevenueRow {
        private final String carName;
        private final String licensePlate;
        private final int trips;
        private final long grossRevenue;
        private final long netRevenue;

        public CarRevenueRow(String carName, String licensePlate, int trips, long grossRevenue, long netRevenue) {
            this.carName = carName;
            this.licensePlate = licensePlate;
            this.trips = trips;
            this.grossRevenue = grossRevenue;
            this.netRevenue = netRevenue;
        }

        public String getCarName() { return carName; }
        public String getLicensePlate() { return licensePlate; }
        public int getTrips() { return trips; }
        public long getGrossRevenue() { return grossRevenue; }
        public long getNetRevenue() { return netRevenue; }
    }

    public static class OwnerAccountingReport {
        private String periodType;
        private long totalGrossRevenue;
        private long totalPlatformFee;
        private long totalNetRevenue;
        private int totalOrders;
        private int completedOrders;
        private int activeOrders;
        private int pendingOrders;
        private int cancelledOrders;
        private final List<PeriodRow> periodRows = new ArrayList<>();
        private final List<CarRevenueRow> carRows = new ArrayList<>();

        public String getPeriodType() { return periodType; }
        public void setPeriodType(String periodType) { this.periodType = periodType; }
        public long getTotalGrossRevenue() { return totalGrossRevenue; }
        public void setTotalGrossRevenue(long totalGrossRevenue) { this.totalGrossRevenue = totalGrossRevenue; }
        public long getTotalPlatformFee() { return totalPlatformFee; }
        public void setTotalPlatformFee(long totalPlatformFee) { this.totalPlatformFee = totalPlatformFee; }
        public long getTotalNetRevenue() { return totalNetRevenue; }
        public void setTotalNetRevenue(long totalNetRevenue) { this.totalNetRevenue = totalNetRevenue; }
        public int getTotalOrders() { return totalOrders; }
        public void setTotalOrders(int totalOrders) { this.totalOrders = totalOrders; }
        public int getCompletedOrders() { return completedOrders; }
        public void setCompletedOrders(int completedOrders) { this.completedOrders = completedOrders; }
        public int getActiveOrders() { return activeOrders; }
        public void setActiveOrders(int activeOrders) { this.activeOrders = activeOrders; }
        public int getPendingOrders() { return pendingOrders; }
        public void setPendingOrders(int pendingOrders) { this.pendingOrders = pendingOrders; }
        public int getCancelledOrders() { return cancelledOrders; }
        public void setCancelledOrders(int cancelledOrders) { this.cancelledOrders = cancelledOrders; }
        public List<PeriodRow> getPeriodRows() { return periodRows; }
        public List<CarRevenueRow> getCarRows() { return carRows; }

        public long getAvgOrderValue() {
            int valid = completedOrders + activeOrders;
            return valid > 0 ? totalGrossRevenue / valid : 0;
        }

        public int getCompletionRate() {
            return totalOrders > 0 ? (int) Math.round((completedOrders * 100.0) / totalOrders) : 0;
        }
    }

    public OwnerAccountingReport getReport(int ownerId, String period) {
        String normalizedPeriod = "month";
        if ("week".equalsIgnoreCase(period)) {
            normalizedPeriod = "week";
        } else if ("quarter".equalsIgnoreCase(period)) {
            normalizedPeriod = "quarter";
        }

        OwnerAccountingReport report = new OwnerAccountingReport();
        report.setPeriodType(normalizedPeriod);

        try (Connection conn = DBConnection.getConnection()) {
            Set<String> orderCols = getTableColumns(conn, "rental_orders");

            String dateCol = orderCols.contains("created_at") ? "r.created_at"
                    : (orderCols.contains("start_time") ? "r.start_time" : "NOW()");
            String netExpr = orderCols.contains("owner_net_amount") ? "r.owner_net_amount" : "ROUND(r.total_amount * 0.85)";
            String ownerFilter = orderCols.contains("owner_id") ? " (c.owner_id = ? OR r.owner_id = ?) " : " c.owner_id = ? ";
            boolean hasOrderOwnerId = orderCols.contains("owner_id");

            String dateFilterSql;
            String groupLabelSql;
            String groupSortSql;

            if ("week".equals(normalizedPeriod)) {
                dateFilterSql = " AND " + dateCol + " >= DATE_SUB(CURDATE(), INTERVAL 8 WEEK) ";
                groupLabelSql = " CONCAT('Tuần ', WEEK(" + dateCol + ", 1), '/', YEAR(" + dateCol + ")) ";
                groupSortSql = " YEARWEEK(" + dateCol + ", 1) ";
            } else if ("quarter".equals(normalizedPeriod)) {
                dateFilterSql = " AND YEAR(" + dateCol + ") = YEAR(CURDATE()) ";
                groupLabelSql = " CONCAT('Quý ', QUARTER(" + dateCol + "), '/', YEAR(" + dateCol + ")) ";
                groupSortSql = " QUARTER(" + dateCol + ") ";
            } else {
                dateFilterSql = " AND " + dateCol + " >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) ";
                groupLabelSql = " DATE_FORMAT(" + dateCol + ", 'Tháng %m/%Y') ";
                groupSortSql = " DATE_FORMAT(" + dateCol + ", '%Y-%m') ";
            }

            String summarySql =
                "SELECT " +
                "  COUNT(*) AS total_orders, " +
                "  SUM(CASE WHEN r.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_orders, " +
                "  SUM(CASE WHEN r.status IN ('CONFIRMED', 'AWAITING_DEPOSIT', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS active_orders, " +
                "  SUM(CASE WHEN r.status = 'PENDING_OWNER' THEN 1 ELSE 0 END) AS pending_orders, " +
                "  SUM(CASE WHEN r.status IN ('CANCELLED', 'REJECTED') THEN 1 ELSE 0 END) AS cancelled_orders, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN r.total_amount ELSE 0 END), 0) AS gross_rev, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN " + netExpr + " ELSE 0 END), 0) AS net_rev " +
                "FROM rental_orders r " +
                "LEFT JOIN cars c ON r.car_id = c.id " +
                "WHERE " + ownerFilter + dateFilterSql;

            String periodSql =
                "SELECT " +
                "  " + groupLabelSql + " AS period_label, " +
                "  " + groupSortSql + " AS sort_key, " +
                "  COUNT(*) AS order_cnt, " +
                "  SUM(CASE WHEN r.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_cnt, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN r.total_amount ELSE 0 END), 0) AS gross_rev, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN " + netExpr + " ELSE 0 END), 0) AS net_rev " +
                "FROM rental_orders r " +
                "LEFT JOIN cars c ON r.car_id = c.id " +
                "WHERE " + ownerFilter + dateFilterSql +
                "GROUP BY period_label, sort_key " +
                "ORDER BY sort_key ASC";

            String carSql =
                "SELECT " +
                "  c.name AS car_name, " +
                "  c.license_plate, " +
                "  COUNT(r.id) AS trips, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN r.total_amount ELSE 0 END), 0) AS gross_rev, " +
                "  COALESCE(SUM(CASE WHEN r.status IN ('CONFIRMED', 'IN_PROGRESS', 'COMPLETED') THEN " + netExpr + " ELSE 0 END), 0) AS net_rev " +
                "FROM cars c " +
                "LEFT JOIN rental_orders r ON r.car_id = c.id " + dateFilterSql +
                "WHERE c.owner_id = ? " +
                "GROUP BY c.id, c.name, c.license_plate " +
                "ORDER BY net_rev DESC";

            // 1. KPI Tổng hợp
            try (PreparedStatement ps = conn.prepareStatement(summarySql)) {
                ps.setInt(1, ownerId);
                if (hasOrderOwnerId) ps.setInt(2, ownerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        long gross = toLong(rs.getBigDecimal("gross_rev"));
                        long net = toLong(rs.getBigDecimal("net_rev"));
                        report.setTotalOrders(rs.getInt("total_orders"));
                        report.setCompletedOrders(rs.getInt("completed_orders"));
                        report.setActiveOrders(rs.getInt("active_orders"));
                        report.setPendingOrders(rs.getInt("pending_orders"));
                        report.setCancelledOrders(rs.getInt("cancelled_orders"));
                        report.setTotalGrossRevenue(gross);
                        report.setTotalNetRevenue(net);
                        report.setTotalPlatformFee(Math.max(0, gross - net));
                    }
                }
            }

            // 2. Chi tiết từng kỳ
            try (PreparedStatement ps = conn.prepareStatement(periodSql)) {
                ps.setInt(1, ownerId);
                if (hasOrderOwnerId) ps.setInt(2, ownerId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        long gross = toLong(rs.getBigDecimal("gross_rev"));
                        long net = toLong(rs.getBigDecimal("net_rev"));
                        report.getPeriodRows().add(new PeriodRow(
                                rs.getString("period_label"),
                                rs.getInt("order_cnt"),
                                rs.getInt("completed_cnt"),
                                gross,
                                Math.max(0, gross - net),
                                net
                        ));
                    }
                }
            }

            // 3. Doanh thu theo từng xe của chủ xe
            try (PreparedStatement ps = conn.prepareStatement(carSql)) {
                ps.setInt(1, ownerId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        report.getCarRows().add(new CarRevenueRow(
                                rs.getString("car_name"),
                                rs.getString("license_plate"),
                                rs.getInt("trips"),
                                toLong(rs.getBigDecimal("gross_rev")),
                                toLong(rs.getBigDecimal("net_rev"))
                        ));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return report;
    }

    private Set<String> getTableColumns(Connection conn, String tableName) throws SQLException {
        Set<String> cols = new HashSet<>();
        String sql = "SELECT * FROM " + tableName + " LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData meta = rs.getMetaData();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                String name = meta.getColumnName(i);
                if (name != null) cols.add(name.toLowerCase());
            }
        }
        return cols;
    }

    private long toLong(BigDecimal value) {
        return value == null ? 0L : value.longValue();
    }
}