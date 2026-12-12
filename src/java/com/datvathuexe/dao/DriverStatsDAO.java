package com.datvathuexe.dao;

import com.datvathuexe.util.DBConnection;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Set;

public class DriverStatsDAO {

    public static class DriverStats {
        private long todayRevenue;
        private long weekRevenue;
        private long monthRevenue;
        private int todayTrips;
        private int totalCompletedTrips;
        private int totalAssignedTrips;
        private double completionRate = 100.0;
        private double avgRating = 5.0;
        private int dailyTripTarget = 10;

        public long getTodayRevenue() { return todayRevenue; }
        public void setTodayRevenue(long todayRevenue) { this.todayRevenue = todayRevenue; }

        public long getWeekRevenue() { return weekRevenue; }
        public void setWeekRevenue(long weekRevenue) { this.weekRevenue = weekRevenue; }

        public long getMonthRevenue() { return monthRevenue; }
        public void setMonthRevenue(long monthRevenue) { this.monthRevenue = monthRevenue; }

        public int getTodayTrips() { return todayTrips; }
        public void setTodayTrips(int todayTrips) { this.todayTrips = todayTrips; }

        public int getTotalCompletedTrips() { return totalCompletedTrips; }
        public void setTotalCompletedTrips(int totalCompletedTrips) { this.totalCompletedTrips = totalCompletedTrips; }

        public int getTotalAssignedTrips() { return totalAssignedTrips; }
        public void setTotalAssignedTrips(int totalAssignedTrips) { this.totalAssignedTrips = totalAssignedTrips; }

        public double getCompletionRate() { return completionRate; }
        public void setCompletionRate(double completionRate) { this.completionRate = completionRate; }

        public double getAvgRating() { return avgRating; }
        public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

        public int getDailyTripTarget() { return dailyTripTarget; }
        public void setDailyTripTarget(int dailyTripTarget) { this.dailyTripTarget = dailyTripTarget; }

        public int getDailyProgressPercent() {
            if (dailyTripTarget <= 0) return 0;
            int pct = (int) Math.round((todayTrips * 100.0) / dailyTripTarget);
            return Math.min(100, Math.max(0, pct));
        }
    }

    public DriverStats getStatsByDriverId(int driverId) {
        DriverStats stats = new DriverStats();
        try (Connection conn = DBConnection.getConnection()) {
            String table = resolveRideTable(conn);
            if (table == null) {
                return stats;
            }

            Set<String> cols = getTableColumns(conn, table);
            String driverCol = pickFirst(cols, "driver_id", "assigned_driver_id");
            String fareCol = pickFirst(cols, "driver_income", "final_fare", "total_fare", "estimated_fare", "price");
            String timeCol = pickFirst(cols, "completed_at", "updated_at", "created_at");
            String statusCol = pickFirst(cols, "status");

            if (driverCol == null || fareCol == null) {
                return stats;
            }

            String completedCond = (statusCol != null)
                    ? "UPPER(TRIM(" + statusCol + ")) = 'COMPLETED'"
                    : "1=1";

            String todayCond = (timeCol != null)
                    ? "DATE(" + timeCol + ") = CURDATE()"
                    : "1=1";
            String weekCond = (timeCol != null)
                    ? timeCol + " >= DATE_SUB(CURDATE(), INTERVAL 6 DAY)"
                    : "1=1";
            String monthCond = (timeCol != null)
                    ? "YEAR(" + timeCol + ") = YEAR(CURDATE()) AND MONTH(" + timeCol + ") = MONTH(CURDATE())"
                    : "1=1";

            String sql =
                "SELECT " +
                "  COUNT(*) AS total_assigned, " +
                "  SUM(CASE WHEN " + completedCond + " THEN 1 ELSE 0 END) AS total_completed, " +
                "  SUM(CASE WHEN " + completedCond + " AND " + todayCond + " THEN 1 ELSE 0 END) AS today_trips, " +
                "  COALESCE(SUM(CASE WHEN " + completedCond + " AND " + todayCond + " THEN " + fareCol + " ELSE 0 END), 0) AS today_rev, " +
                "  COALESCE(SUM(CASE WHEN " + completedCond + " AND " + weekCond + " THEN " + fareCol + " ELSE 0 END), 0) AS week_rev, " +
                "  COALESCE(SUM(CASE WHEN " + completedCond + " AND " + monthCond + " THEN " + fareCol + " ELSE 0 END), 0) AS month_rev " +
                "FROM " + table + " WHERE " + driverCol + " = ?";

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, driverId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int assigned = rs.getInt("total_assigned");
                        int completed = rs.getInt("total_completed");
                        stats.setTotalAssignedTrips(assigned);
                        stats.setTotalCompletedTrips(completed);
                        stats.setTodayTrips(rs.getInt("today_trips"));
                        stats.setTodayRevenue(rs.getLong("today_rev"));
                        stats.setWeekRevenue(rs.getLong("week_rev"));
                        stats.setMonthRevenue(rs.getLong("month_rev"));
                        if (assigned > 0) {
                            stats.setCompletionRate(Math.round((completed * 1000.0) / assigned) / 10.0);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return stats;
    }

    private String resolveRideTable(Connection conn) throws SQLException {
        String[] candidates = {"ride_bookings", "rides", "driver_rides"};
        DatabaseMetaData meta = conn.getMetaData();
        for (String name : candidates) {
            try (ResultSet rs = meta.getTables(conn.getCatalog(), null, name, new String[]{"TABLE"})) {
                if (rs.next()) {
                    return name;
                }
            }
        }
        return null;
    }

    private Set<String> getTableColumns(Connection conn, String tableName) throws SQLException {
        Set<String> cols = new HashSet<>();
        try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM " + tableName + " LIMIT 1");
             ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData meta = rs.getMetaData();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                cols.add(meta.getColumnName(i).toLowerCase());
            }
        }
        return cols;
    }

    private String pickFirst(Set<String> cols, String... names) {
        for (String n : names) {
            if (cols.contains(n.toLowerCase())) {
                return n;
            }
        }
        return null;
    }
}