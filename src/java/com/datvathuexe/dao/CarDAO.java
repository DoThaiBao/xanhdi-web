package com.datvathuexe.dao;

import com.datvathuexe.model.Car;
import com.datvathuexe.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class CarDAO {

    /**
     * Lấy tất cả xe đang mở cho thuê trên sàn (ẩn xe PAUSED / INACTIVE / active = 0).
     */
    public List<Car> findAllAvailable() {
        List<Car> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection()) {
            Set<String> cols = getTableColumns(conn, "cars");
            List<String> conditions = new ArrayList<>();

            if (cols.contains("status")) {
                conditions.add("(status IS NULL OR UPPER(TRIM(status)) = 'AVAILABLE')");
            }
            if (cols.contains("active")) {
                conditions.add("(active IS NULL OR active = 1)");
            }

            StringBuilder sql = new StringBuilder("SELECT * FROM cars");
            if (!conditions.isEmpty()) {
                sql.append(" WHERE ").append(String.join(" AND ", conditions));
            }
            sql.append(" ORDER BY id DESC");

            try (PreparedStatement ps = conn.prepareStatement(sql.toString());
                 ResultSet rs = ps.executeQuery()) {
                Set<String> rsCols = getColumns(rs);
                while (rs.next()) {
                    list.add(mapRow(rs, rsCols));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Tìm chi tiết 1 xe theo ID trực tiếp từ CSDL.
     */
    public Car findById(int id) {
        String sql = "SELECT * FROM cars WHERE id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs, getColumns(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Lấy tất cả xe thuộc quyền quản lý của 1 chủ xe (cả đang lên sàn và đang tạm ẩn).
     */
    public List<Car> findByOwnerId(int ownerId) {
        List<Car> list = new ArrayList<>();
        String sql = "SELECT * FROM cars WHERE owner_id = ? ORDER BY id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                Set<String> cols = getColumns(rs);
                while (rs.next()) {
                    list.add(mapRow(rs, cols));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean isLicensePlateExists(String licensePlate) {
        if (licensePlate == null || licensePlate.trim().isEmpty()) {
            return false;
        }
        String sql = "SELECT 1 FROM cars WHERE UPPER(TRIM(license_plate)) = UPPER(TRIM(?)) LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, licensePlate.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Đưa xe lên sàn (AVAILABLE, active=1) hoặc tạm hạ sàn (PAUSED, active=0).
     * Chỉ cho phép đúng chủ xe (ownerId) thao tác.
     */
    public boolean updateCarListingStatus(int carId, int ownerId, boolean putOnline) {
        String newStatus = putOnline ? "AVAILABLE" : "PAUSED";
        int activeFlag = putOnline ? 1 : 0;

        try (Connection conn = DBConnection.getConnection()) {
            Set<String> cols = getTableColumns(conn, "cars");
            List<String> setClauses = new ArrayList<>();
            List<Object> params = new ArrayList<>();

            if (cols.contains("status")) {
                setClauses.add("status = ?");
                params.add(newStatus);
            }
            if (cols.contains("active")) {
                setClauses.add("active = ?");
                params.add(activeFlag);
            }
            if (setClauses.isEmpty()) {
                return false;
            }

            String sql = "UPDATE cars SET " + String.join(", ", setClauses) + " WHERE id = ? AND owner_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int idx = 1;
                for (Object p : params) {
                    ps.setObject(idx++, p);
                }
                ps.setInt(idx++, carId);
                ps.setInt(idx, ownerId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Cập nhật ảnh chính của xe (đồng bộ image_url và thumbnail).
     */
    public boolean updateCarImage(int carId, int ownerId, String imageUrl) {
        if (imageUrl == null || imageUrl.trim().isEmpty()) {
            return false;
        }
        String cleanUrl = imageUrl.trim();
        try (Connection conn = DBConnection.getConnection()) {
            Set<String> cols = getTableColumns(conn, "cars");
            List<String> setClauses = new ArrayList<>();
            List<Object> params = new ArrayList<>();

            if (cols.contains("image_url")) {
                setClauses.add("image_url = ?");
                params.add(cleanUrl);
            }
            if (cols.contains("thumbnail")) {
                setClauses.add("thumbnail = ?");
                params.add(cleanUrl);
            }
            if (setClauses.isEmpty()) {
                return false;
            }

            String sql = "UPDATE cars SET " + String.join(", ", setClauses) + " WHERE id = ? AND owner_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int idx = 1;
                for (Object p : params) {
                    ps.setObject(idx++, p);
                }
                ps.setInt(idx++, carId);
                ps.setInt(idx, ownerId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Cập nhật thông tin xe + ảnh chính (KHÔNG đổi biển số xe).
     * Chỉ cho phép đúng chủ xe (ownerId) thao tác.
     */
    public boolean updateOwnerCar(Car car, int ownerId) {
        if (car == null || car.getId() <= 0 || ownerId <= 0) {
            return false; 
        }
        try (Connection conn = DBConnection.getConnection()) {
            Set<String> cols = getTableColumns(conn, "cars");
            List<String> setClauses = new ArrayList<>();
            List<Object> params = new ArrayList<>();

            if (cols.contains("name") && car.getName() != null && !car.getName().trim().isEmpty()) {
                setClauses.add("name = ?");
                params.add(car.getName().trim());
            }
            if (cols.contains("fuel_type") && car.getFuelType() != null && !car.getFuelType().trim().isEmpty()) {
                setClauses.add("fuel_type = ?");
                params.add(car.getFuelType().trim());
            }
            if (cols.contains("transmission") && car.getTransmission() != null && !car.getTransmission().trim().isEmpty()) {
                setClauses.add("transmission = ?");
                params.add(car.getTransmission().trim());
            }
            if (cols.contains("seats") && car.getSeats() > 0) {
                setClauses.add("seats = ?");
                params.add(car.getSeats());
            }
            if (cols.contains("province_name") && car.getProvinceName() != null && !car.getProvinceName().trim().isEmpty()) {
                setClauses.add("province_name = ?");
                params.add(car.getProvinceName().trim());
            }
            if (cols.contains("district_name") && car.getDistrictName() != null) {
                setClauses.add("district_name = ?");
                params.add(car.getDistrictName().trim());
            }
            if (cols.contains("price_per_day") && car.getPricePerDay() > 0) {
                setClauses.add("price_per_day = ?");
                params.add(car.getPricePerDay());
            }
            if (cols.contains("battery_or_fuel_percent") && car.getBatteryOrFuelPercent() > 0) {
                setClauses.add("battery_or_fuel_percent = ?");
                params.add(Math.min(100, Math.max(10, car.getBatteryOrFuelPercent())));
            }
            if (cols.contains("description") && car.getDescription() != null) {
                setClauses.add("description = ?");
                params.add(car.getDescription().trim());
            }
            if (car.getImageUrl() != null && !car.getImageUrl().trim().isEmpty()) {
                String cleanImg = car.getImageUrl().trim();
                if (cols.contains("image_url")) {
                    setClauses.add("image_url = ?");
                    params.add(cleanImg);
                }
                if (cols.contains("thumbnail")) {
                    setClauses.add("thumbnail = ?");
                    params.add(cleanImg);
                }
            }

            if (setClauses.isEmpty()) {
                return false;
            }

            String sql = "UPDATE cars SET " + String.join(", ", setClauses) + " WHERE id = ? AND owner_id = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int idx = 1;
                for (Object p : params) {
                    ps.setObject(idx++, p);
                }
                ps.setInt(idx++, car.getId());
                ps.setInt(idx, ownerId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean insertOwnerCar(Car car) {
        return insertOwnerCarReturnId(car) > 0;
    }

    /**
     * Thêm xe mới và trả về carId vừa tạo (> 0) để gắn bộ ảnh vào đúng xe đó.
     */
    public int insertOwnerCarReturnId(Car car) {
        String plate = car.getLicensePlate() != null ? car.getLicensePlate().trim().toUpperCase() : "";
        if (plate.isEmpty() || isLicensePlateExists(plate)) {
            return -1;
        }

        try (Connection conn = DBConnection.getConnection()) {
            Set<String> cols = getTableColumns(conn, "cars");

            List<String> insertCols = new ArrayList<>();
            List<Object> params = new ArrayList<>();

            addIfExists(cols, insertCols, params, "owner_id", car.getOwnerId());
            addIfExists(cols, insertCols, params, "owner_name", safeStr(car.getOwnerName()));
            addIfExists(cols, insertCols, params, "owner_phone", safeStr(car.getOwnerPhone()));
            addIfExists(cols, insertCols, params, "name", safeStr(car.getName()));
            addIfExists(cols, insertCols, params, "license_plate", plate);
            addIfExists(cols, insertCols, params, "province_id", car.getProvinceId() > 0 ? car.getProvinceId() : null);
            addIfExists(cols, insertCols, params, "province_name", safeStr(car.getProvinceName()));
            addIfExists(cols, insertCols, params, "district_name", safeStr(car.getDistrictName()));
            addIfExists(cols, insertCols, params, "seats", car.getSeats() > 0 ? car.getSeats() : 5);
            addIfExists(cols, insertCols, params, "transmission",
                    (car.getTransmission() != null && !car.getTransmission().isEmpty()) ? car.getTransmission() : "Số tự động");
            addIfExists(cols, insertCols, params, "fuel_type",
                    (car.getFuelType() != null && !car.getFuelType().isEmpty()) ? car.getFuelType() : "ELECTRIC");
            addIfExists(cols, insertCols, params, "price_per_day", car.getPricePerDay());
            addIfExists(cols, insertCols, params, "avg_rating", car.getAvgRating() > 0 ? car.getAvgRating() : 5.0);
            addIfExists(cols, insertCols, params, "trip_count", car.getTripCount());
            addIfExists(cols, insertCols, params, "battery_or_fuel_percent",
                    car.getBatteryOrFuelPercent() > 0 ? car.getBatteryOrFuelPercent() : 95);
            addIfExists(cols, insertCols, params, "description", safeStr(car.getDescription()));

            String img = safeStr(car.getImageUrl());
            addIfExists(cols, insertCols, params, "image_url", img);
            addIfExists(cols, insertCols, params, "thumbnail", img);
            addIfExists(cols, insertCols, params, "status",
                    (car.getStatus() != null && !car.getStatus().isEmpty()) ? car.getStatus() : "AVAILABLE");
            addIfExists(cols, insertCols, params, "active", 1);

            if (insertCols.isEmpty()) {
                return -1;
            }

            StringBuilder sql = new StringBuilder("INSERT INTO cars (");
            StringBuilder placeholders = new StringBuilder(" VALUES (");
            for (int i = 0; i < insertCols.size(); i++) {
                if (i > 0) {
                    sql.append(", ");
                    placeholders.append(", ");
                }
                sql.append(insertCols.get(i));
                placeholders.append("?");
            }
            sql.append(")").append(placeholders).append(")");

            try (PreparedStatement ps = conn.prepareStatement(sql.toString(), Statement.RETURN_GENERATED_KEYS)) {
                for (int i = 0; i < params.size(); i++) {
                    ps.setObject(i + 1, params.get(i));
                }
                if (ps.executeUpdate() > 0) {
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            return keys.getInt(1);
                        }
                    }
                    return 1;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    private void addIfExists(Set<String> tableCols, List<String> insertCols, List<Object> params, String col, Object val) {
        if (tableCols.contains(col.toLowerCase()) && val != null) {
            insertCols.add(col);
            params.add(val);
        }
    }

    private String safeStr(String s) {
        return s == null ? "" : s.trim();
    }

    private Set<String> getTableColumns(Connection conn, String tableName) throws SQLException {
        Set<String> cols = new HashSet<>();
        String sql = "SELECT * FROM " + tableName + " LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            cols.addAll(getColumns(rs));
        }
        return cols;
    }

    private Set<String> getColumns(ResultSet rs) throws SQLException {
        Set<String> cols = new HashSet<>();
        ResultSetMetaData meta = rs.getMetaData();
        int count = meta.getColumnCount();
        for (int i = 1; i <= count; i++) {
            String label = meta.getColumnLabel(i);
            if (label != null) cols.add(label.toLowerCase());
            String name = meta.getColumnName(i);
            if (name != null) cols.add(name.toLowerCase());
        }
        return cols;
    }

    private Car mapRow(ResultSet rs, Set<String> cols) throws SQLException {
        Car c = new Car();
        if (cols.contains("id")) c.setId(rs.getInt("id"));
        if (cols.contains("owner_id")) c.setOwnerId(rs.getInt("owner_id"));
        if (cols.contains("owner_name")) c.setOwnerName(rs.getString("owner_name"));
        if (cols.contains("owner_phone")) c.setOwnerPhone(rs.getString("owner_phone"));
        if (cols.contains("name")) c.setName(rs.getString("name"));
        if (cols.contains("license_plate")) c.setLicensePlate(rs.getString("license_plate"));
        if (cols.contains("province_id")) c.setProvinceId(rs.getInt("province_id"));
        if (cols.contains("province_name")) c.setProvinceName(rs.getString("province_name"));
        if (cols.contains("district_name")) c.setDistrictName(rs.getString("district_name"));
        if (cols.contains("seats")) c.setSeats(rs.getInt("seats"));
        if (cols.contains("transmission")) c.setTransmission(rs.getString("transmission"));
        if (cols.contains("fuel_type")) c.setFuelType(rs.getString("fuel_type"));
        if (cols.contains("price_per_day")) c.setPricePerDay(rs.getLong("price_per_day"));
        if (cols.contains("avg_rating")) c.setAvgRating(rs.getDouble("avg_rating"));
        if (cols.contains("trip_count")) c.setTripCount(rs.getInt("trip_count"));
        if (cols.contains("battery_or_fuel_percent")) c.setBatteryOrFuelPercent(rs.getInt("battery_or_fuel_percent"));
        if (cols.contains("description")) c.setDescription(rs.getString("description"));
        if (cols.contains("thumbnail")) c.setThumbnail(rs.getString("thumbnail"));
        if (cols.contains("image_url")) c.setImageUrl(rs.getString("image_url"));
        if (cols.contains("status")) {
            String st = rs.getString("status");
            if (st != null && !st.trim().isEmpty()) c.setStatus(st.trim());
        }
        if (cols.contains("active")) {
            int act = rs.getInt("active");
            c.setActive(act);
            if (act == 0 && (c.getStatus() == null || "AVAILABLE".equalsIgnoreCase(c.getStatus()))) {
                c.setStatus("PAUSED");
            }
        }
        return c;
    }
}