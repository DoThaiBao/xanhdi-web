package com.datvathuexe.util;

import com.datvathuexe.dao.CarDAO;
import com.datvathuexe.model.Car;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Lớp cầu nối lấy 100% dữ liệu xe và tỉnh/thành trực tiếp từ MySQL (xanhdi_db).
 * Không còn lưu cứng danh sách xe mẫu trong code.
 */
public class CarStore {

    private static final CarDAO carDAO = new CarDAO();

    /**
     * Lấy toàn bộ xe đang mở cho thuê (AVAILABLE & active = 1) từ bảng cars.
     */
    public static List<Car> getAllCars() {
        return carDAO.findAllAvailable();
    }

    /**
     * Tìm chi tiết 1 xe theo ID từ bảng cars.
     */
    public static Car findById(Integer id) {
        if (id == null || id <= 0) {
            return null;
        }
        return carDAO.findById(id);
    }

    public static Car findById(int id) {
        if (id <= 0) {
            return null;
        }
        return carDAO.findById(id);
    }

    /**
     * Lấy danh sách tỉnh/thành từ bảng provinces trong MySQL.
     */
    public static Map<Integer, String> getProvinces() {
        Map<Integer, String> map = new LinkedHashMap<>();
        String sql = "SELECT id, name FROM provinces ORDER BY id ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getInt("id"), rs.getString("name"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (map.isEmpty()) {
            String fallbackSql =
                "SELECT DISTINCT province_id, province_name FROM cars " +
                "WHERE province_id IS NOT NULL AND province_name IS NOT NULL AND TRIM(province_name) <> '' " +
                "ORDER BY province_id ASC";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(fallbackSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    map.put(rs.getInt("province_id"), rs.getString("province_name"));
                }
            } catch (Exception ignored) {}
        }

        return map;
    }
}