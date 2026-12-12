package com.datvathuexe.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class RouteValidator {

    private static final double VN_MIN_LAT = 8.1;
    private static final double VN_MAX_LAT = 23.5;
    private static final double VN_MIN_LNG = 102.0;
    private static final double VN_MAX_LNG = 109.6;

    private static final double MIN_ROAD_KM = 1.0;
    private static final int MAX_ROAD_KM = 500;
    private static final int MAX_DURATION_MINUTES = 840; // 14 giờ lái xe
    private static final double MAX_DETOUR_RATIO = 3.5;
    private static final double MAX_PICKUP_FROM_DRIVER_PROVINCE_KM = 130.0;

    private static final Pattern CODE_PATTERN = Pattern.compile("\"code\"\\s*:\\s*\"([^\"]+)\"");
    private static final Pattern DIST_PATTERN = Pattern.compile("\"distance\"\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)");
    private static final Pattern DUR_PATTERN = Pattern.compile("\"duration\"\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)");

    // Tọa độ trung tâm các tỉnh/thành phố phổ biến để chặn điểm đón quá xa vùng hoạt động của tài xế
    private static final Map<String, double[]> PROVINCE_CENTERS = new HashMap<>();

    static {
        PROVINCE_CENTERS.put("hồ chí minh", new double[]{10.7769, 106.7009});
        PROVINCE_CENTERS.put("hà nội", new double[]{21.0285, 105.8542});
        PROVINCE_CENTERS.put("đà nẵng", new double[]{16.0544, 108.2022});
        PROVINCE_CENTERS.put("huế", new double[]{16.4637, 107.5909});
        PROVINCE_CENTERS.put("cần thơ", new double[]{10.0452, 105.7469});
        PROVINCE_CENTERS.put("hải phòng", new double[]{20.8449, 106.6881});
        PROVINCE_CENTERS.put("khánh hòa", new double[]{12.2388, 109.1967});
        PROVINCE_CENTERS.put("nha trang", new double[]{12.2388, 109.1967});
        PROVINCE_CENTERS.put("lâm đồng", new double[]{11.9404, 108.4583});
        PROVINCE_CENTERS.put("đà lạt", new double[]{11.9404, 108.4583});
        PROVINCE_CENTERS.put("bà rịa", new double[]{10.4114, 107.1362});
        PROVINCE_CENTERS.put("vũng tàu", new double[]{10.4114, 107.1362});
        PROVINCE_CENTERS.put("bình dương", new double[]{11.1604, 106.6775});
        PROVINCE_CENTERS.put("đồng nai", new double[]{10.9574, 106.8427});
        PROVINCE_CENTERS.put("quảng nam", new double[]{15.5394, 108.0191});
        PROVINCE_CENTERS.put("quảng ninh", new double[]{20.9599, 107.0425});
        PROVINCE_CENTERS.put("nghệ an", new double[]{18.6796, 105.6813});
        PROVINCE_CENTERS.put("thanh hóa", new double[]{19.8067, 105.7852});
        PROVINCE_CENTERS.put("đắk lắk", new double[]{12.6667, 108.0500});
        PROVINCE_CENTERS.put("bình định", new double[]{13.7820, 109.2197});
        PROVINCE_CENTERS.put("kiên giang", new double[]{10.0125, 105.0809});
    }

    public static class RouteCheckResult {
        private final boolean valid;
        private final String errorMessage;
        private final int distanceKm;
        private final double exactKm;
        private final int durationMinutes;

        private RouteCheckResult(boolean valid, String errorMessage, int distanceKm, double exactKm, int durationMinutes) {
            this.valid = valid;
            this.errorMessage = errorMessage;
            this.distanceKm = distanceKm;
            this.exactKm = exactKm;
            this.durationMinutes = durationMinutes;
        }

        public static RouteCheckResult ok(int distanceKm, double exactKm, int durationMinutes) {
            return new RouteCheckResult(true, "", distanceKm, exactKm, durationMinutes);
        }

        public static RouteCheckResult fail(String message) {
            return new RouteCheckResult(false, message, 0, 0.0, 0);
        }

        public boolean isValid() { return valid; }
        public String getErrorMessage() { return errorMessage; }
        public int getDistanceKm() { return distanceKm; }
        public double getExactKm() { return exactKm; }
        public int getDurationMinutes() { return durationMinutes; }
    }

    public static RouteCheckResult validateAndMeasure(
            Double pickupLat, Double pickupLng,
            Double dropoffLat, Double dropoffLng,
            String driverProvinceName) {

        if (pickupLat == null || pickupLng == null || dropoffLat == null || dropoffLng == null) {
            return RouteCheckResult.fail("Vui lòng chọn điểm đón và điểm đến từ danh sách địa chỉ gợi ý hợp lệ.");
        }
        if (Double.isNaN(pickupLat) || Double.isNaN(pickupLng)
                || Double.isNaN(dropoffLat) || Double.isNaN(dropoffLng)) {
            return RouteCheckResult.fail("Tọa độ địa điểm không hợp lệ.");
        }

        // 1. Kiểm tra tọa độ phải nằm trong lãnh thổ Việt Nam
        if (!isInVietnam(pickupLat, pickupLng)) {
            return RouteCheckResult.fail("Điểm đón nằm ngoài phạm vi lãnh thổ Việt Nam.");
        }
        if (!isInVietnam(dropoffLat, dropoffLng)) {
            return RouteCheckResult.fail("Điểm đến nằm ngoài phạm vi lãnh thổ Việt Nam.");
        }

        // 2. Kiểm tra khoảng cách đường chim bay tối thiểu/tối đa
        double straightKm = haversineKm(pickupLat, pickupLng, dropoffLat, dropoffLng);
        if (straightKm < 0.5) {
            return RouteCheckResult.fail("Điểm đón và điểm đến trùng nhau hoặc quá gần (tối thiểu 1 km).");
        }
        if (straightKm > MAX_ROAD_KM) {
            return RouteCheckResult.fail("Khoảng cách vượt quá giới hạn phục vụ tối đa " + MAX_ROAD_KM + " km/chuyến.");
        }

        // 3. Kiểm tra điểm đón có nằm quá xa tỉnh/thành hoạt động của tài xế không
        double[] center = findProvinceCenter(driverProvinceName);
        if (center != null) {
            double distToDriverArea = haversineKm(pickupLat, pickupLng, center[0], center[1]);
            if (distToDriverArea > MAX_PICKUP_FROM_DRIVER_PROVINCE_KM) {
                return RouteCheckResult.fail("Điểm đón cách khu vực hoạt động của tài xế (" + driverProvinceName
                        + ") khoảng " + Math.round(distToDriverArea)
                        + " km, vượt quá phạm vi đón khách (130 km). Vui lòng chọn tài xế ở gần điểm đón.");
            }
        }

        // 4. Gọi OSRM tính quãng đường lái xe thực tế trên đường bộ
        try {
            String apiUrl = String.format(java.util.Locale.US,
                    "https://router.project-osrm.org/route/v1/driving/%.6f,%.6f;%.6f,%.6f?overview=false",
                    pickupLng, pickupLat, dropoffLng, dropoffLat);

            HttpURLConnection conn = (HttpURLConnection) new URL(apiUrl).openConnection();
            conn.setRequestMethod("GET");
            conn.setRequestProperty("User-Agent", "XanhDiRideBooking/1.0");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(6000);

            int status = conn.getResponseCode();
            if (status != 200) {
                return RouteCheckResult.fail("Không thể xác định lộ trình ô tô giữa hai điểm này (vị trí có thể không có đường xe chạy).");
            }

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) {
                    sb.append(line);
                }
            }
            String json = sb.toString();

            Matcher codeM = CODE_PATTERN.matcher(json);
            if (!codeM.find() || !"Ok".equalsIgnoreCase(codeM.group(1))) {
                return RouteCheckResult.fail("Không tìm thấy đường ô tô kết nối điểm đón và điểm đến (có thể ở ngoài đảo/trên biển hoặc khu vực không hợp lệ).");
            }

            Matcher distM = DIST_PATTERN.matcher(json);
            Matcher durM = DUR_PATTERN.matcher(json);
            if (!distM.find() || !durM.find()) {
                return RouteCheckResult.fail("Dữ liệu tuyến đường trả về không hợp lệ, vui lòng chọn lại điểm đón/trả.");
            }

            double roadKm = Double.parseDouble(distM.group(1)) / 1000.0;
            int durationMin = Math.max(1, (int) Math.ceil(Double.parseDouble(durM.group(1)) / 60.0));

            if (roadKm < MIN_ROAD_KM) {
                return RouteCheckResult.fail("Quãng đường di chuyển thực tế quá ngắn (dưới 1 km). Vui lòng chọn điểm đến hợp lệ.");
            }

            int roundedKm = (int) Math.ceil(roadKm);
            if (roundedKm > MAX_ROAD_KM) {
                return RouteCheckResult.fail("Quãng đường thực tế (" + roundedKm + " km) vượt quá giới hạn tối đa " + MAX_ROAD_KM + " km/chuyến.");
            }

            // Chặn tuyến đường vòng vèo bất thường / vượt phà biển dài
            if (straightKm >= 3.0 && (roadKm / straightKm) > MAX_DETOUR_RATIO) {
                return RouteCheckResult.fail("Lộ trình có dấu hiệu bất thường (đường đi thực tế " + Math.round(roadKm)
                        + " km quá dài so với vị trí địa lý). Vui lòng kiểm tra lại điểm đón/điểm đến.");
            }

            if (durationMin > MAX_DURATION_MINUTES) {
                return RouteCheckResult.fail("Thời gian di chuyển dự kiến vượt quá 14 giờ liên tục, không đảm bảo an toàn vận hành.");
            }

            return RouteCheckResult.ok(roundedKm, Math.round(roadKm * 10.0) / 10.0, durationMin);

        } catch (Exception e) {
            return RouteCheckResult.fail("Hệ thống định tuyến tạm thời không phản hồi. Vui lòng thử chọn lại địa chỉ sau vài giây.");
        }
    }

    private static boolean isInVietnam(double lat, double lng) {
        return lat >= VN_MIN_LAT && lat <= VN_MAX_LAT && lng >= VN_MIN_LNG && lng <= VN_MAX_LNG;
    }

    private static double[] findProvinceCenter(String provinceName) {
        if (provinceName == null || provinceName.trim().isEmpty()) return null;
        String norm = provinceName.trim().toLowerCase();
        for (Map.Entry<String, double[]> entry : PROVINCE_CENTERS.entrySet()) {
            if (norm.contains(entry.getKey())) {
                return entry.getValue();
            }
        }
        return null;
    }

    private static double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double r = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        return r * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }
}