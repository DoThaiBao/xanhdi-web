package com.datvathuexe.dao;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class DriverProfileDAO {

    public DriverProfileDAO() {
        new DriverVehiclePhotoDAO();
        new DriverDutyDAO();
        ensureSeedData();
    }

    private void ensureSeedData() {
        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM driver_profiles")) {
            if (rs.next() && rs.getInt(1) == 0) {
                seedInitialDrivers(conn);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void seedInitialDrivers(Connection conn) throws SQLException {
        String sql =
            "INSERT INTO driver_profiles " +
            "(id, full_name, short_name, phone, province_name, " +
            " vehicle_name, vehicle_class, seats, license_plate, thumbnail, " +
            " experience_years, bio, diligence_score, avg_rating, rating_count, completed_trips, active) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1) " +
            "ON DUPLICATE KEY UPDATE active = 1";

        Object[][] seeds = new Object[][]{
            {2, "Trần Văn Hùng", "Tài xế Hùng", "0902222222", "TP. Hồ Chí Minh",
             "VinFast VF 8 Plus 5 chỗ", "EV_4", 5, "51K-999.22",
             "https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80",
             6, "Xe điện 5 chỗ chuyên tuyến sân bay Tân Sơn Nhất & đi tỉnh, đón đúng giờ, lái êm.", 100, 5.0, 48, 48},
            {201, "Nguyễn Đức Minh", "Tài xế Minh", "0912345001", "TP. Huế",
             "VinFast VF 6S Eco 5 chỗ", "EV_4", 5, "75A-501.01",
             "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80",
             5, "Xe điện 5 chỗ rành tuyến Huế – Phú Bài – Đà Nẵng, hỗ trợ hành lý chu đáo.", 100, 5.0, 36, 36},
            {202, "Phạm Quốc Bảo", "Tài xế Bảo", "0912345002", "Hà Nội",
             "VinFast VF 8 Eco 5 chỗ", "EV_4", 5, "30K-501.02",
             "https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80",
             7, "Xe điện 5 chỗ đón tiễn Nội Bài & công tác liên tỉnh phía Bắc.", 100, 5.0, 54, 54},
            {203, "Lê Quang Dũng", "Tài xế Dũng", "0912345003", "Đà Nẵng",
             "BYD Atto 3 5 chỗ", "EV_4", 5, "43A-501.03",
             "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80",
             6, "Xe điện 5 chỗ phục vụ nội thành Đà Nẵng, Hội An & Bà Nà.", 99, 4.9, 42, 42},
            {210, "Nguyễn Đức Long", "Tài xế Long", "0912346001", "TP. Hồ Chí Minh",
             "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "51K-701.01",
             "https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80",
             8, "SUV điện 7 chỗ rộng rãi cho gia đình & đoàn đi sân bay/liên tỉnh.", 100, 5.0, 62, 62},
            {213, "Phạm Hữu Nghĩa", "Tài xế Nghĩa", "0912346004", "TP. Huế",
             "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "75A-701.04",
             "https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80",
             8, "Xe điện 7 chỗ rộng rãi, phục vụ đoàn khách tham quan & sự kiện tại Huế.", 99, 4.9, 47, 47},
            {220, "Nguyễn Văn Kiên", "Tài xế Kiên", "0912347001", "TP. Hồ Chí Minh",
             "Mazda CX-5 5 chỗ", "GAS_7", 5, "51H-502.01",
             "https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80",
             7, "Xe 5 chỗ lái êm, chuyên tuyến TP.HCM & các tỉnh lân cận.", 100, 5.0, 52, 52},
            {230, "Nguyễn Hữu Toàn", "Tài xế Toàn", "0935112002", "TP. Hồ Chí Minh",
             "Toyota Fortuner 7 chỗ", "GAS_7", 7, "51H-702.02",
             "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80",
             9, "Xe 7 chỗ gầm cao đi tỉnh xa & đưa đón đoàn đông người.", 100, 5.0, 74, 74}
        };

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (Object[] row : seeds) {
                ps.setInt(1, (Integer) row[0]);
                ps.setString(2, (String) row[1]);
                ps.setString(3, (String) row[2]);
                ps.setString(4, (String) row[3]);
                ps.setString(5, (String) row[4]);
                ps.setString(6, (String) row[5]);
                ps.setString(7, (String) row[6]);
                ps.setInt(8, (Integer) row[7]);
                ps.setString(9, (String) row[8]);
                ps.setString(10, (String) row[9]);
                ps.setInt(11, (Integer) row[10]);
                ps.setString(12, (String) row[11]);
                ps.setInt(13, (Integer) row[12]);
                ps.setDouble(14, (Double) row[13]);
                ps.setInt(15, (Integer) row[14]);
                ps.setInt(16, (Integer) row[15]);
                ps.addBatch();
            }
            ps.executeBatch();
        }

        String dutySql =
            "INSERT INTO driver_duty_status (driver_id, is_online, updated_at) " +
            "SELECT id, 1, CURRENT_TIMESTAMP FROM driver_profiles " +
            "ON DUPLICATE KEY UPDATE is_online = 1, updated_at = CURRENT_TIMESTAMP";
        try (Statement st = conn.createStatement()) {
            st.executeUpdate(dutySql);
        }
    }

    public List<DriverProfile> findAll() {
        List<DriverProfile> list = new ArrayList<>();
        String sql =
            "SELECT dp.*, vp.photo_1, vp.photo_2, vp.photo_3 " +
            "FROM driver_profiles dp " +
            "LEFT JOIN driver_vehicle_photos vp ON vp.driver_id = dp.id " +
            "WHERE dp.active = 1 " +
            "ORDER BY dp.diligence_score DESC, dp.avg_rating DESC, dp.id ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public DriverProfile findById(int driverId) {
        String sql =
            "SELECT dp.*, vp.photo_1, vp.photo_2, vp.photo_3 " +
            "FROM driver_profiles dp " +
            "LEFT JOIN driver_vehicle_photos vp ON vp.driver_id = dp.id " +
            "WHERE dp.id = ? " +
            "LIMIT 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean insertProfile(DriverProfile d) {
        String sql =
            "INSERT INTO driver_profiles " +
            "(id, full_name, short_name, phone, province_name, " +
            " vehicle_name, vehicle_class, seats, license_plate, thumbnail, " +
            " experience_years, bio, diligence_score, avg_rating, rating_count, completed_trips, active) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1) " +
            "ON DUPLICATE KEY UPDATE " +
            "  full_name = VALUES(full_name), short_name = VALUES(short_name), phone = VALUES(phone), active = 1";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, d.getId());
            ps.setString(2, d.getFullName());
            ps.setString(3, d.getShortName());
            ps.setString(4, d.getPhone());
            ps.setString(5, d.getProvinceName());
            ps.setString(6, d.getVehicleName());
            ps.setString(7, d.getVehicleClass());
            ps.setInt(8, d.getSeats());
            ps.setString(9, d.getLicensePlate());
            ps.setString(10, d.getThumbnail());
            ps.setInt(11, d.getExperienceYears());
            ps.setString(12, d.getBio());
            ps.setInt(13, d.getDiligenceScore());
            ps.setDouble(14, d.getAvgRating());
            ps.setInt(15, d.getRatingCount());
            ps.setInt(16, d.getCompletedTrips());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public void adjustDiligence(int driverId, int delta) {
        String sql =
            "UPDATE driver_profiles " +
            "SET diligence_score = GREATEST(0, LEAST(100, diligence_score + ?)) " +
            "WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, delta);
            ps.setInt(2, driverId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void recordCompletedTrip(int driverId) {
        String sql =
            "UPDATE driver_profiles " +
            "SET completed_trips = completed_trips + 1, " +
            "    diligence_score = LEAST(100, diligence_score + 1) " +
            "WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void addRating(int driverId, int stars) {
        int validStars = Math.max(1, Math.min(5, stars));
        String sql =
            "UPDATE driver_profiles " +
            "SET avg_rating = ROUND(((avg_rating * rating_count) + ?) / (rating_count + 1), 2), " +
            "    rating_count = rating_count + 1, " +
            "    diligence_score = CASE WHEN ? <= 2 THEN GREATEST(0, diligence_score - 2) ELSE diligence_score END " +
            "WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, validStars);
            ps.setInt(2, validStars);
            ps.setInt(3, driverId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private DriverProfile mapRow(ResultSet rs) throws SQLException {
        DriverProfile d = new DriverProfile();
        d.setId(rs.getInt("id"));
        d.setFullName(rs.getString("full_name"));
        d.setShortName(rs.getString("short_name"));
        d.setPhone(rs.getString("phone"));
        d.setVehicleName(rs.getString("vehicle_name"));
        d.setVehicleClass(rs.getString("vehicle_class"));
        d.setSeats(rs.getInt("seats"));
        d.setLicensePlate(rs.getString("license_plate"));
        d.setProvinceName(rs.getString("province_name"));
        d.setExperienceYears(rs.getInt("experience_years"));
        d.setDiligenceScore(rs.getInt("diligence_score"));
        d.setAvgRating(rs.getDouble("avg_rating"));
        d.setRatingCount(rs.getInt("rating_count"));
        d.setCompletedTrips(rs.getInt("completed_trips"));
        d.setBio(rs.getString("bio"));

        String dbThumb = safeTrim(rs.getString("thumbnail"));
        List<String> gallery = new ArrayList<>();
        addIfPresent(gallery, rs.getString("photo_1"));
        addIfPresent(gallery, rs.getString("photo_2"));
        addIfPresent(gallery, rs.getString("photo_3"));

        if (!gallery.isEmpty()) {
            d.setThumbnail(gallery.get(0));
            d.setGalleryPhotos(gallery);
        } else {
            d.setThumbnail(dbThumb);
            if (!dbThumb.isEmpty()) {
                gallery.add(dbThumb);
            }
            d.setGalleryPhotos(gallery);
        }
        return d;
    }

    private void addIfPresent(List<String> list, String url) {
        String clean = safeTrim(url);
        if (!clean.isEmpty() && !list.contains(clean)) {
            list.add(clean);
        }
    }

    private String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }
}