package com.datvathuexe.util;

import com.datvathuexe.model.Car;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class CarStore {
    private static final List<Car> CARS = new ArrayList<>();
    private static final Map<Integer, String> PROVINCES = new LinkedHashMap<>();

    static {
        PROVINCES.put(1, "TP. Hồ Chí Minh");
        PROVINCES.put(2, "Hà Nội");
        PROVINCES.put(3, "Đà Nẵng");
        PROVINCES.put(4, "Cần Thơ");
        PROVINCES.put(5, "TP. Huế");

        String imgEv5a = "https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=800&q=80";
        String imgEv5b = "https://images.unsplash.com/photo-1560958089-b8a1929cea89?auto=format&fit=crop&w=800&q=80";
        String imgEv5c = "https://images.unsplash.com/photo-1619767886558-efdc259cde1a?auto=format&fit=crop&w=800&q=80";
        String imgEv7a = "https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=800&q=80";
        String imgGas5a = "https://images.unsplash.com/photo-1550355291-bbee04a92027?auto=format&fit=crop&w=800&q=80";
        String imgGas7a = "https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?auto=format&fit=crop&w=800&q=80";

        int id = 1;

        // ==================== 1. 10 XE ĐIỆN 5 CHỖ ====================
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 8 Plus", "51K-868.68", 1, "TP. Hồ Chí Minh", "Quận 7",
               5, "Số tự động", "ELECTRIC", 1250000L, 4.9, 128, imgEv5a,
               "SUV điện 5 chỗ cao cấp, hỗ trợ lái thông minh, sạc pin >= 90%, giảm 15% EV.", 92);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 6S Eco", "75A-224.89", 5, "TP. Huế", "Thuận Hóa",
               5, "Số tự động", "ELECTRIC", 790000L, 4.9, 64, imgEv5c,
               "Gọn gàng chạy phố Huế và đèo Hải Vân, tiết kiệm năng lượng, giảm 15% EV.", 90);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 8 Eco", "30K-701.15", 2, "Hà Nội", "Cầu Giấy",
               5, "Số tự động", "ELECTRIC", 1120000L, 4.8, 102, imgEv5b,
               "Xe điện 5 chỗ rộng rãi đi nội thành Hà Nội & nghỉ dưỡng cuối tuần, giảm 15% EV.", 88);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "BYD Atto 3 Dynamic", "43A-619.40", 3, "Đà Nẵng", "Hải Châu",
               5, "Số tự động", "ELECTRIC", 950000L, 4.9, 77, imgEv5a,
               "SUV điện 5 chỗ thiết kế thể thao, màn hình xoay thông minh, giảm 15% EV.", 94);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 6 Plus", "65A-318.22", 4, "Cần Thơ", "Ninh Kiều",
               5, "Số tự động", "ELECTRIC", 830000L, 4.8, 53, imgEv5c,
               "Xe điện 5 chỗ êm ái khám phá miền Tây, điều hòa mát sâu, giảm 15% EV.", 91);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Hyundai Ioniq 5", "51K-942.71", 1, "TP. Hồ Chí Minh", "Thủ Đức",
               5, "Số tự động", "ELECTRIC", 1450000L, 5.0, 89, imgEv5a,
               "Xe điện 5 chỗ sạc siêu nhanh, không gian cabin phẳng rộng rãi, giảm 15% EV.", 96);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 7S", "30K-882.50", 2, "Hà Nội", "Tây Hồ",
               5, "Số tự động", "ELECTRIC", 1050000L, 4.9, 68, imgEv5b,
               "Kiểu dáng crossover điện 5 chỗ cá tính, vận hành bốc và mượt, giảm 15% EV.", 89);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 8 Lux", "43A-830.19", 3, "Đà Nẵng", "Sơn Trà",
               5, "Số tự động", "ELECTRIC", 1320000L, 4.9, 95, imgEv5a,
               "Bản Lux ghế da sang trọng, phù hợp đi biển & công tác Đà Nẵng, giảm 15% EV.", 93);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "BYD Sealion 6 DM-i", "75A-412.66", 5, "TP. Huế", "Phú Xuân",
               5, "Số tự động", "ELECTRIC", 1180000L, 4.8, 46, imgEv5c,
               "Xe điện 5 chỗ vận hành ổn định đường dài, cách âm tốt, giảm 15% EV.", 87);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 7 Plus", "65A-509.84", 4, "Cần Thơ", "Cái Răng",
               5, "Số tự động", "ELECTRIC", 1090000L, 4.9, 61, imgEv5b,
               "Xe điện 5 chỗ gầm cao linh hoạt, camera 360 hỗ trợ đỗ xe dễ dàng, giảm 15% EV.", 90);

        // ==================== 2. 10 XE ĐIỆN 7 CHỖ ====================
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Eco", "51K-777.01", 1, "TP. Hồ Chí Minh", "Quận 7",
               7, "Số tự động", "ELECTRIC", 1750000L, 5.0, 84, imgEv7a,
               "SUV điện 7 chỗ đầu bảng, 3 hàng ghế rộng rãi cho đại gia đình, giảm 15% EV.", 95);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Plus", "30K-666.02", 2, "Hà Nội", "Cầu Giấy",
               7, "Số tự động", "ELECTRIC", 1950000L, 5.0, 72, imgEv7a,
               "Bản Plus 7 chỗ tiện nghi cao cấp, cửa sổ trời toàn cảnh, giảm 15% EV.", 92);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Eco", "43A-555.03", 3, "Đà Nẵng", "Hải Châu",
               7, "Số tự động", "ELECTRIC", 1720000L, 4.9, 59, imgEv7a,
               "Xe điện 7 chỗ lý tưởng cho đoàn 5–7 người đi Bà Nà & Hội An, giảm 15% EV.", 90);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Plus", "65A-444.04", 4, "Cần Thơ", "Ninh Kiều",
               7, "Số tự động", "ELECTRIC", 1880000L, 4.9, 44, imgEv7a,
               "Khoang hành khách 7 chỗ thoải mái cho chuyến đi gia đình miền Tây, giảm 15% EV.", 88);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Eco", "75A-333.05", 5, "TP. Huế", "Thuận Hóa",
               7, "Số tự động", "ELECTRIC", 1700000L, 4.9, 38, imgEv7a,
               "Xe điện 7 chỗ gầm cao êm ái, phù hợp nhóm khách tham quan cố đô, giảm 15% EV.", 91);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Plus", "51K-222.06", 1, "TP. Hồ Chí Minh", "Bình Thạnh",
               7, "Số tự động", "ELECTRIC", 1920000L, 4.9, 67, imgEv7a,
               "SUV điện 7 chỗ trang bị đầy đủ an toàn chủ động, sạc đầy bàn giao, giảm 15% EV.", 94);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Eco", "30K-111.07", 2, "Hà Nội", "Đống Đa",
               7, "Số tự động", "ELECTRIC", 1760000L, 4.8, 55, imgEv7a,
               "Xe điện 7 chỗ chạy êm không tiếng ồn, tiết kiệm chi phí đường dài, giảm 15% EV.", 86);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Plus", "43A-909.08", 3, "Đà Nẵng", "Thanh Khê",
               7, "Số tự động", "ELECTRIC", 1900000L, 5.0, 49, imgEv7a,
               "SUV điện 7 chỗ rộng rãi, cốp sau lớn chứa nhiều vali, giảm 15% EV.", 93);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Eco", "65A-808.09", 4, "Cần Thơ", "Bình Thủy",
               7, "Số tự động", "ELECTRIC", 1740000L, 4.8, 33, imgEv7a,
               "Xe điện 7 chỗ vận hành mượt mà trên mọi cung đường đồng bằng, giảm 15% EV.", 89);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "VinFast VF 9 Plus", "75A-707.10", 5, "TP. Huế", "Phú Xuân",
               7, "Số tự động", "ELECTRIC", 1860000L, 4.9, 41, imgEv7a,
               "Xe điện 7 chỗ tiện nghi cao cấp, bàn giao pin >= 85%, giảm 15% EV.", 92);

        // ==================== 3. 10 XE XĂNG 5 CHỖ ====================
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Mazda CX-5 Luxury 5 chỗ", "51H-120.11", 1, "TP. Hồ Chí Minh", "Quận 1",
               5, "Số tự động", "GASOLINE", 980000L, 4.9, 145, imgGas5a,
               "Crossover xăng 5 chỗ lái chuẩn xác, nội thất tinh tế, đầy đủ bảo hiểm.", 90);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Honda HR-V RS 5 chỗ", "30H-220.12", 2, "Hà Nội", "Ba Đình",
               5, "Số tự động", "GASOLINE", 890000L, 4.8, 118, imgGas5a,
               "Xe xăng 5 chỗ nhỏ gọn linh hoạt, tiết kiệm nhiên liệu trong phố.", 85);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Hyundai Tucson 2.0 5 chỗ", "43H-320.13", 3, "Đà Nẵng", "Hải Châu",
               5, "Số tự động", "GASOLINE", 1020000L, 4.9, 92, imgGas5a,
               "SUV xăng 5 chỗ rộng rãi, phù hợp đi du lịch miền Trung.", 88);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Corolla Cross 5 chỗ", "65H-420.14", 4, "Cần Thơ", "Ninh Kiều",
               5, "Số tự động", "GASOLINE", 950000L, 4.9, 81, imgGas5a,
               "Xe xăng 5 chỗ bền bỉ, vận hành êm ái, dễ lái cho mọi hành trình.", 92);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Kia Seltos 1.5 Turbo 5 chỗ", "75H-520.15", 5, "TP. Huế", "Thuận Hóa",
               5, "Số tự động", "GASOLINE", 840000L, 4.8, 74, imgGas5a,
               "SUV đô thị 5 chỗ trẻ trung, gầm cao thoáng tầm nhìn tại Huế.", 86);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Mazda CX-5 Signature 5 chỗ", "51H-620.16", 1, "TP. Hồ Chí Minh", "Quận 3",
               5, "Số tự động", "GASOLINE", 1080000L, 4.9, 110, imgGas5a,
               "Xe xăng 5 chỗ bản cao cấp, cách âm tốt, sẵn sàng giao xe nhanh.", 94);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Camry 2.5Q 5 chỗ", "30H-720.17", 2, "Hà Nội", "Hoàn Kiếm",
               5, "Số tự động", "GASOLINE", 1350000L, 5.0, 97, imgGas5a,
               "Sedan xăng 5 chỗ sang trọng, phù hợp tiếp khách & công tác.", 91);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Mitsubishi Xforce Ultimate 5 chỗ", "43H-820.18", 3, "Đà Nẵng", "Ngũ Hành Sơn",
               5, "Số tự động", "GASOLINE", 860000L, 4.8, 63, imgGas5a,
               "Xe xăng 5 chỗ gầm cao 222mm, 4 chế độ lái linh hoạt.", 89);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Honda Civic RS 5 chỗ", "65H-920.19", 4, "Cần Thơ", "Ninh Kiều",
               5, "Số tự động", "GASOLINE", 960000L, 4.9, 58, imgGas5a,
               "Xe xăng 5 chỗ thể thao, đầm chắc trên cao tốc miền Tây.", 87);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Hyundai Creta Cao cấp 5 chỗ", "75H-020.20", 5, "TP. Huế", "Phú Xuân",
               5, "Số tự động", "GASOLINE", 820000L, 4.8, 51, imgGas5a,
               "Xe xăng 5 chỗ tiện nghi hiện đại, bảo dưỡng định kỳ đầy đủ.", 90);

        // ==================== 4. 10 XE XĂNG 7 CHỖ ====================
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Innova Cross 7 chỗ", "43A-779.10", 3, "Đà Nẵng", "Hải Châu",
               7, "Số tự động", "GASOLINE", 1100000L, 4.9, 134, imgGas7a,
               "Xe 7 chỗ gia đình êm ái cho hành trình Đà Nẵng - Hội An - Huế.", 90);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Fortuner Legender 7 chỗ", "51H-130.21", 1, "TP. Hồ Chí Minh", "Quận 7",
               7, "Số tự động", "GASOLINE", 1320000L, 4.9, 116, imgGas7a,
               "SUV xăng 7 chỗ gầm cao khỏe khoắn, đi tỉnh & địa hình đa dạng.", 92);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Ford Everest Titanium 7 chỗ", "30H-230.22", 2, "Hà Nội", "Cầu Giấy",
               7, "Số tự động", "GASOLINE", 1480000L, 5.0, 104, imgGas7a,
               "SUV 7 chỗ cao cấp, không gian rộng và an toàn cho chuyến đi xa.", 89);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Mitsubishi Xpander Cross 7 chỗ", "65H-330.23", 4, "Cần Thơ", "Ninh Kiều",
               7, "Số tự động", "GASOLINE", 850000L, 4.8, 129, imgGas7a,
               "MPV 7 chỗ tiết kiệm nhiên liệu, ghế linh hoạt cho gia đình đông người.", 88);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Kia Sorento Signature 7 chỗ", "75H-430.24", 5, "TP. Huế", "Thuận Hóa",
               7, "Số tự động", "GASOLINE", 1260000L, 4.9, 79, imgGas7a,
               "Xe xăng 7 chỗ sang trọng, đủ tiện nghi cho chuyến đi gia đình.", 91);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Hyundai Custin 2.0 7 chỗ", "51H-530.25", 1, "TP. Hồ Chí Minh", "Quận 10",
               7, "Số tự động", "GASOLINE", 1220000L, 4.9, 86, imgGas7a,
               "MPV 7 chỗ cửa trượt tiện lợi, hàng ghế thương gia thoải mái.", 93);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Innova Cross G 7 chỗ", "30H-630.26", 2, "Hà Nội", "Thanh Xuân",
               7, "Số tự động", "GASOLINE", 1050000L, 4.8, 94, imgGas7a,
               "Xe 7 chỗ vận hành ổn định, dễ điều khiển cả phố và cao tốc.", 87);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Ford Everest Sport 7 chỗ", "43H-730.27", 3, "Đà Nẵng", "Cẩm Lệ",
               7, "Số tự động", "GASOLINE", 1360000L, 4.9, 71, imgGas7a,
               "SUV 7 chỗ ngoại hình thể thao, động cơ mạnh mẽ đường đèo dốc.", 90);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Toyota Veloz Cross Top 7 chỗ", "65H-830.28", 4, "Cần Thơ", "Cái Răng",
               7, "Số tự động", "GASOLINE", 830000L, 4.8, 108, imgGas7a,
               "Xe 7 chỗ gọn gàng, gập ghế phẳng linh hoạt chở nhiều đồ.", 85);
        addCar(id++, 3, "Lê Hoàng Chủ Xe", "0903333333",
               "Mazda CX-8 Deluxe 7 chỗ", "75H-930.29", 5, "TP. Huế", "Phú Xuân",
               7, "Số tự động", "GASOLINE", 1240000L, 4.9, 66, imgGas7a,
               "SUV xăng 7 chỗ thiết kế lịch lãm, lái êm và bám đường tốt.", 92);
    }

    private static void addCar(int id, int ownerId, String ownerName, String ownerPhone,
                               String name, String plate, int provId, String provName, String district,
                               int seats, String trans, String fuel, long price, double rating,
                               int trips, String thumb, String desc, int batteryOrFuel) {
        Car c = new Car();
        c.setId(id);
        c.setOwnerId(ownerId);
        c.setOwnerName(ownerName);
        c.setOwnerPhone(ownerPhone);
        c.setName(name);
        c.setLicensePlate(plate);
        c.setProvinceId(provId);
        c.setProvinceName(provName);
        c.setDistrictName(district);
        c.setSeats(seats);
        c.setTransmission(trans);
        c.setFuelType(fuel);
        c.setPricePerDay(price);
        c.setAvgRating(rating);
        c.setTripCount(trips);
        c.setThumbnail(thumb);
        c.setDescription(desc);
        c.setBatteryOrFuelPercent(batteryOrFuel);
        CARS.add(c);
    }

    public static Map<Integer, String> getProvinces() {
        return PROVINCES;
    }

    public static List<Car> getAllCars() {
        return CARS;
    }

    public static Car findById(int id) {
        for (Car c : CARS) {
            if (c.getId() == id) return c;
        }
        return null;
    }
}