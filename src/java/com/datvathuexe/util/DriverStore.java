package com.datvathuexe.util;

import com.datvathuexe.model.DriverProfile;
import java.util.ArrayList;
import java.util.List;

public class DriverStore {
    private static final List<DriverProfile> DRIVERS = new ArrayList<>();

    static {
        String imgEv5a = "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80";
        String imgEv5b = "https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80";
        String imgEv5c = "https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80";
        String imgEv7a = "https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80";
        String imgGas5a = "https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80";
        String imgGas7a = "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80";

        // Tài khoản tài xế đăng nhập mẫu giữ ID = 2 (0902222222 / Xanhdi123) - Xe điện 5 chỗ
        add(2, "Trần Văn Hùng", "Tài xế Hùng", "0902222222",
                "VinFast VF 8 Plus 5 chỗ", "EV_4", 5, "51K-999.22", "TP. Hồ Chí Minh", imgEv5b,
                6, 100, 5.0, 48,
                "Xe điện 5 chỗ chuyên tuyến sân bay Tân Sơn Nhất & đi tỉnh, đón đúng giờ, lái êm.");

        int nextId = 201;

        // ==================== 1. THÊM 9 XE ĐIỆN 5 CHỖ (TỔNG 10 XE ĐIỆN 5 CHỖ) ====================
        add(nextId++, "Nguyễn Đức Minh", "Tài xế Minh", "0912345001",
                "VinFast VF 6S Eco 5 chỗ", "EV_4", 5, "75A-501.01", "TP. Huế", imgEv5a,
                5, 100, 5.0, 36,
                "Xe điện 5 chỗ rành tuyến Huế – Phú Bài – Đà Nẵng, hỗ trợ hành lý chu đáo.");
        add(nextId++, "Phạm Quốc Bảo", "Tài xế Bảo", "0912345002",
                "VinFast VF 8 Eco 5 chỗ", "EV_4", 5, "30K-501.02", "Hà Nội", imgEv5c,
                7, 100, 5.0, 54,
                "Xe điện 5 chỗ đón tiễn Nội Bài & công tác liên tỉnh phía Bắc.");
        add(nextId++, "Lê Quang Dũng", "Tài xế Dũng", "0912345003",
                "BYD Atto 3 5 chỗ", "EV_4", 5, "43A-501.03", "Đà Nẵng", imgEv5a,
                6, 99, 4.9, 42,
                "Xe điện 5 chỗ phục vụ nội thành Đà Nẵng, Hội An & Bà Nà.");
        add(nextId++, "Võ Thành Nam", "Tài xế Nam", "0912345004",
                "VinFast VF 7S 5 chỗ", "EV_4", 5, "65A-501.04", "Cần Thơ", imgEv5c,
                4, 100, 5.0, 29,
                "Xe điện 5 chỗ đi tỉnh miền Tây, xe sạch sẽ, không mùi.");
        addCarDriverPair(nextId++, "Đặng Hoàng Phúc", "Tài xế Phúc", "0912345005",
                "Hyundai Ioniq 5 5 chỗ", "EV_4", 5, "51K-501.05", "TP. Hồ Chí Minh", imgEv5b,
                8, 100, 5.0, 65,
                "Xe điện 5 chỗ cao cấp, chuyên đưa đón khách VIP & sân bay.");
        add(nextId++, "Bùi Anh Khoa", "Tài xế Khoa", "0912345006",
                "VinFast VF 8 Lux 5 chỗ", "EV_4", 5, "30K-501.06", "Hà Nội", imgEv5a,
                5, 98, 4.9, 37,
                "Xe điện 5 chỗ lịch sự, đúng giờ, phục vụ chuyên nghiệp.");
        add(nextId++, "Ngô Minh Trí", "Tài xế Trí", "0912345007",
                "VinFast VF 7 Plus 5 chỗ", "EV_4", 5, "43A-501.07", "Đà Nẵng", imgEv5c,
                6, 100, 5.0, 45,
                "Xe điện 5 chỗ đi công tác & du lịch miền Trung.");
        add(nextId++, "Huỳnh Thanh Tùng", "Tài xế Tùng", "0912345008",
                "BYD Sealion 6 5 chỗ", "EV_4", 5, "75A-501.08", "TP. Huế", imgEv5a,
                7, 100, 5.0, 39,
                "Xe điện 5 chỗ vận hành êm ái, rành đường cố đô.");
        add(nextId++, "Phan Văn Hậu", "Tài xế Hậu", "0912345009",
                "VinFast VF 6 Plus 5 chỗ", "EV_4", 5, "65A-501.09", "Cần Thơ", imgEv5c,
                4, 97, 4.9, 31,
                "Xe điện 5 chỗ thân thiện, hỗ trợ khách hàng tận tâm.");

        // ==================== 2. 10 XE ĐIỆN 7 CHỖ ====================
        add(nextId++, "Nguyễn Đức Long", "Tài xế Long", "0912346001",
                "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "51K-701.01", "TP. Hồ Chí Minh", imgEv7a,
                8, 100, 5.0, 62,
                "SUV điện 7 chỗ rộng rãi cho gia đình & đoàn đi sân bay/liên tỉnh.");
        add(nextId++, "Trần Quốc Việt", "Tài xế Việt", "0912346002",
                "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "30K-701.02", "Hà Nội", imgEv7a,
                9, 100, 5.0, 71,
                "SUV điện 7 chỗ cao cấp, chuyên tuyến Hà Nội – Nội Bài – tỉnh lân cận.");
        add(nextId++, "Lê Minh Hoàng", "Tài xế Hoàng", "0912346003",
                "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "43A-701.03", "Đà Nẵng", imgEv7a,
                7, 100, 5.0, 53,
                "Xe điện 7 chỗ thoải mái cho nhóm du lịch Đà Nẵng – Hội An – Huế.");
        add(nextId++, "Phạm Hữu Nghĩa", "Tài xế Nghĩa", "0912346004",
                "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "75A-701.04", "TP. Huế", imgEv7a,
                8, 99, 4.9, 47,
                "Xe điện 7 chỗ rộng rãi, phục vụ đoàn khách tham quan & sự kiện tại Huế.");
        add(nextId++, "Đỗ Văn Khánh", "Tài xế Khánh", "0912346005",
                "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "65A-701.05", "Cần Thơ", imgEv7a,
                6, 100, 5.0, 44,
                "Xe điện 7 chỗ đi gia đình miền Tây, khoang ghế rộng thoáng.");
        add(nextId++, "Vũ Quang Huy", "Tài xế Huy", "0912346006",
                "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "51K-701.06", "TP. Hồ Chí Minh", imgEv7a,
                7, 100, 5.0, 58,
                "Xe điện 7 chỗ bản Plus tiện nghi, lái an toàn, đúng giờ.");
        add(nextId++, "Bùi Đức Anh", "Tài xế Anh", "0912346007",
                "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "30K-701.07", "Hà Nội", imgEv7a,
                6, 98, 4.9, 49,
                "Xe điện 7 chỗ chuyên chạy đường dài & đưa đón đoàn công tác.");
        add(nextId++, "Ngô Quốc Đạt", "Tài xế Đạt", "0912346008",
                "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "43A-701.08", "Đà Nẵng", imgEv7a,
                8, 100, 5.0, 61,
                "Xe điện 7 chỗ sang trọng, hỗ trợ hành lý lớn cho gia đình.");
        add(nextId++, "Hồ Thanh Sơn", "Tài xế Sơn", "0912346009",
                "VinFast VF 9 Eco 7 chỗ", "EV_7", 7, "75A-701.09", "TP. Huế", imgEv7a,
                5, 100, 5.0, 34,
                "Xe điện 7 chỗ êm ái, lịch sự, rành mọi tuyến đường khu vực.");
        add(nextId++, "Phan Minh Tâm", "Tài xế Tâm", "0912346010",
                "VinFast VF 9 Plus 7 chỗ", "EV_7", 7, "65A-701.10", "Cần Thơ", imgEv7a,
                7, 99, 4.9, 40,
                "Xe điện 7 chỗ rộng rãi, phục vụ tốt các chuyến đi gia đình & sân bay.");

        // ==================== 3. 10 XE XĂNG 5 CHỖ ====================
        add(nextId++, "Nguyễn Văn Kiên", "Tài xế Kiên", "0912347001",
                "Mazda CX-5 5 chỗ", "GAS_7", 5, "51H-502.01", "TP. Hồ Chí Minh", imgGas5a,
                7, 100, 5.0, 52,
                "Xe 5 chỗ lái êm, chuyên tuyến TP.HCM & các tỉnh lân cận.");
        add(nextId++, "Trần Quang Vinh", "Tài xế Vinh", "0912347002",
                "Honda HR-V 5 chỗ", "GAS_7", 5, "30H-502.02", "Hà Nội", imgGas5a,
                6, 100, 5.0, 46,
                "Xe 5 chỗ linh hoạt tại Hà Nội, đúng giờ, thân thiện.");
        add(nextId++, "Lê Quốc Thái", "Tài xế Thái", "0912347003",
                "Hyundai Tucson 5 chỗ", "GAS_7", 5, "43H-502.03", "Đà Nẵng", imgGas5a,
                8, 99, 4.9, 55,
                "Xe 5 chỗ rộng rãi, chuyên phục vụ khách đi Đà Nẵng – Hội An.");
        add(nextId++, "Phạm Minh Nhật", "Tài xế Nhật", "0912347004",
                "Toyota Corolla Cross 5 chỗ", "GAS_7", 5, "75H-502.04", "TP. Huế", imgGas5a,
                6, 100, 5.0, 38,
                "Xe 5 chỗ bền bỉ, rành tuyến Huế – Đà Nẵng – Quảng Trị.");
        add(nextId++, "Đặng Thanh Phong", "Tài xế Phong", "0912347005",
                "Kia Seltos 5 chỗ", "GAS_7", 5, "65H-502.05", "Cần Thơ", imgGas5a,
                5, 100, 5.0, 33,
                "Xe 5 chỗ đi lại thuận tiện khu vực Cần Thơ & miền Tây.");
        add(nextId++, "Vũ Hoàng Lâm", "Tài xế Lâm", "0912347006",
                "Mazda CX-5 Luxury 5 chỗ", "GAS_7", 5, "51H-502.06", "TP. Hồ Chí Minh", imgGas5a,
                9, 100, 5.0, 68,
                "Xe 5 chỗ nhiều năm kinh nghiệm chạy đường dài & đưa đón sân bay.");
        add(nextId++, "Bùi Quốc Khánh", "Tài xế Khánh2", "0912347007",
                "Toyota Camry 5 chỗ", "GAS_7", 5, "30H-502.07", "Hà Nội", imgGas5a,
                8, 98, 4.9, 51,
                "Xe 5 chỗ lịch sự, chuyên phục vụ khách công tác & hội nghị.");
        add(nextId++, "Ngô Đức Thành", "Tài xế Thành", "0912347008",
                "Mitsubishi Xforce 5 chỗ", "GAS_7", 5, "43H-502.08", "Đà Nẵng", imgGas5a,
                5, 100, 5.0, 41,
                "Xe 5 chỗ gầm cao thoáng đãng, hỗ trợ khách nhiệt tình.");
        add(nextId++, "Huỳnh Minh Hải", "Tài xế Hải", "0912347009",
                "Honda Civic 5 chỗ", "GAS_7", 5, "75H-502.09", "TP. Huế", imgGas5a,
                7, 100, 5.0, 36,
                "Xe 5 chỗ chạy đầm chắc, phục vụ chu đáo tại Huế.");
        add(nextId++, "Phan Quốc Thịnh", "Tài xế Thịnh", "0912347010",
                "Hyundai Creta 5 chỗ", "GAS_7", 5, "65H-502.10", "Cần Thơ", imgGas5a,
                4, 97, 4.9, 28,
                "Xe 5 chỗ gọn gàng, sạch sẽ, đón khách đúng giờ.");

        // ==================== 4. 10 XE XĂNG 7 CHỖ ====================
        add(nextId++, "Lê Quang Dũng", "Tài xế Dũng7", "0935112001",
                "Toyota Innova Cross 7 chỗ", "GAS_7", 7, "43A-702.01", "Đà Nẵng", imgGas7a,
                7, 100, 5.0, 59,
                "Xe 7 chỗ rộng rãi cho gia đình & nhóm công tác khu vực miền Trung.");
        add(nextId++, "Nguyễn Hữu Toàn", "Tài xế Toàn", "0935112002",
                "Toyota Fortuner 7 chỗ", "GAS_7", 7, "51H-702.02", "TP. Hồ Chí Minh", imgGas7a,
                9, 100, 5.0, 74,
                "Xe 7 chỗ gầm cao đi tỉnh xa & đưa đón đoàn đông người.");
        add(nextId++, "Trần Văn Mạnh", "Tài xế Mạnh", "0935112003",
                "Ford Everest 7 chỗ", "GAS_7", 7, "30H-702.03", "Hà Nội", imgGas7a,
                8, 100, 5.0, 63,
                "Xe 7 chỗ mạnh mẽ, chuyên chạy liên tỉnh & sân bay Nội Bài.");
        add(nextId++, "Phạm Quốc Tài", "Tài xế Tài", "0935112004",
                "Mitsubishi Xpander Cross 7 chỗ", "GAS_7", 7, "65H-702.04", "Cần Thơ", imgGas7a,
                6, 99, 4.9, 48,
                "Xe 7 chỗ tiện nghi cho gia đình đi chơi & về quê miền Tây.");
        add(nextId++, "Đặng Minh Quân", "Tài xế Quân", "0935112005",
                "Kia Sorento 7 chỗ", "GAS_7", 7, "75H-702.05", "TP. Huế", imgGas7a,
                7, 100, 5.0, 43,
                "Xe 7 chỗ rộng rãi, êm ái, rành tuyến Huế – Đà Nẵng – Quảng Bình.");
        add(nextId++, "Vũ Thanh Bình", "Tài xế Bình", "0935112006",
                "Hyundai Custin 7 chỗ", "GAS_7", 7, "51H-702.06", "TP. Hồ Chí Minh", imgGas7a,
                6, 100, 5.0, 52,
                "Xe 7 chỗ thoải mái cho gia đình, cửa trượt tiện lợi.");
        add(nextId++, "Bùi Hoàng Nam", "Tài xế Nam7", "0935112007",
                "Toyota Innova Cross 7 chỗ", "GAS_7", 7, "30H-702.07", "Hà Nội", imgGas7a,
                7, 98, 4.9, 45,
                "Xe 7 chỗ đi lại ổn định, hỗ trợ hành lý chu đáo.");
        add(nextId++, "Ngô Văn Phát", "Tài xế Phát", "0935112008",
                "Ford Everest 7 chỗ", "GAS_7", 7, "43A-702.08", "Đà Nẵng", imgGas7a,
                8, 100, 5.0, 57,
                "Xe 7 chỗ phù hợp hành trình dài & du lịch gia đình.");
        add(nextId++, "Huỳnh Quốc Cường", "Tài xế Cường", "0935112009",
                "Toyota Veloz Cross 7 chỗ", "GAS_7", 7, "65H-702.09", "Cần Thơ", imgGas7a,
                5, 100, 5.0, 37,
                "Xe 7 chỗ sạch sẽ, lái cẩn thận, đúng giờ hẹn.");
        add(nextId++, "Phan Đức Hùng", "Tài xế Hùng7", "0935112010",
                "Mazda CX-8 7 chỗ", "GAS_7", 7, "75H-702.10", "TP. Huế", imgGas7a,
                8, 100, 5.0, 49,
                "Xe 7 chỗ sang trọng, phục vụ chu đáo tại Huế & vùng lân cận.");
    }

    private static void addCarDriverPair(int id, String fullName, String shortName, String phone,
                                         String vehicleName, String vehicleClass, int seats, String plate,
                                         String province, String thumb, int exp, int diligence,
                                         double rating, int trips, String bio) {
        add(id, fullName, shortName, phone, vehicleName, vehicleClass, seats, plate,
            province, thumb, exp, diligence, rating, trips, bio);
    }

    private static void add(int id, String fullName, String shortName, String phone,
                            String vehicleName, String vehicleClass, int seats, String plate,
                            String province, String thumb, int exp, int diligence,
                            double rating, int trips, String bio) {
        DriverProfile d = new DriverProfile();
        d.setId(id);
        d.setFullName(fullName);
        d.setShortName(shortName);
        d.setPhone(phone);
        d.setVehicleName(vehicleName);
        d.setVehicleClass(vehicleClass);
        d.setSeats(seats);
        d.setLicensePlate(plate);
        d.setProvinceName(province);
        d.setThumbnail(thumb);
        d.setExperienceYears(exp);
        d.setDiligenceScore(diligence);
        d.setAvgRating(rating);
        d.setRatingCount(trips);
        d.setCompletedTrips(trips);
        d.setBio(bio);
        DRIVERS.add(d);
    }

    public static List<DriverProfile> getAll() {
        return new ArrayList<>(DRIVERS);
    }

    public static DriverProfile findById(int driverId) {
        for (DriverProfile d : DRIVERS) {
            if (d.getId() == driverId) return d;
        }
        return null;
    }

    public static synchronized void adjustDiligence(int driverId, int delta) {
        DriverProfile d = findById(driverId);
        if (d != null) {
            d.setDiligenceScore(d.getDiligenceScore() + delta);
        }
    }

    public static synchronized void recordCompletedTrip(int driverId) {
        DriverProfile d = findById(driverId);
        if (d != null) {
            d.setCompletedTrips(d.getCompletedTrips() + 1);
            d.setDiligenceScore(d.getDiligenceScore() + 1);
        }
    }

    public static synchronized void addRating(int driverId, int stars) {
        DriverProfile d = findById(driverId);
        if (d == null) return;
        int validStars = Math.max(1, Math.min(5, stars));
        int oldCount = d.getRatingCount();
        double newAvg = ((d.getAvgRating() * oldCount) + validStars) / (oldCount + 1);
        d.setAvgRating(newAvg);
        d.setRatingCount(oldCount + 1);

        if (validStars <= 2) {
            d.setDiligenceScore(d.getDiligenceScore() - 2);
        }
    }
}