package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet(
    name = "CarRentalServlet",
    urlPatterns = {"/cars", "/car/detail", "/rental/confirm", "/rental/book", "/customer/rentals", "/invoice"}
)
public class CarRentalServlet extends HttpServlet {

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(6))
            .build();
    private static final Pattern LAT_PATTERN = Pattern.compile("\"lat\"\\s*:\\s*\"(-?\\d+(?:\\.\\d+)?)\"");
    private static final Pattern LON_PATTERN = Pattern.compile("\"lon\"\\s*:\\s*\"(-?\\d+(?:\\.\\d+)?)\"");
    private static final Pattern DIST_PATTERN = Pattern.compile("\"distance\"\\s*:\\s*(\\d+(?:\\.\\d+)?)");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        if ("/cars".equals(path)) {
            handleCarList(request, response);
            return;
        }
        if ("/car/detail".equals(path)) {
            handleCarDetail(request, response, ctx);
            return;
        }
        if ("/rental/confirm".equals(path)) {
            response.sendRedirect(ctx + "/cars");
            return;
        }
        if ("/customer/rentals".equals(path)) {
            User user = getCurrentUser(request);
            if (user == null) {
                response.sendRedirect(ctx + "/login");
                return;
            }
            request.setAttribute("orders", RentalStore.findByCustomerId(user.getId()));
            request.getRequestDispatcher("/WEB-INF/views/customer/rentals.jsp").forward(request, response);
            return;
        }
        if ("/invoice".equals(path)) {
            handleInvoiceView(request, response, ctx);
            return;
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        User user = getCurrentUser(request);
        if (user == null) {
            response.sendRedirect(ctx + "/login");
            return;
        }

        if ("/rental/confirm".equals(path)) {
            handleConfirmDeliveryStep(request, response, user, ctx);
            return;
        }
        if ("/rental/book".equals(path)) {
            handleCreateBooking(request, response, user, ctx);
            return;
        }
        if ("/customer/rentals".equals(path)) {
            String action = request.getParameter("action");
            String orderCode = request.getParameter("orderCode");
            if ("cancelBeforeApprove".equals(action)) {
                String refundDest = request.getParameter("refundDestination");
                String reason = request.getParameter("cancelReason");
                boolean ok = RentalStore.customerCancelBeforeApprove(orderCode, user.getId(), refundDest, reason);
                response.sendRedirect(ctx + "/customer/rentals?cancelled=" + (ok ? "1" : "0"));
                return;
            }
            response.sendRedirect(ctx + "/customer/rentals");
            return;
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    private void handleCarList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String provParam = request.getParameter("provinceId");
        String fuelParam = request.getParameter("fuel");
        String seatsParam = request.getParameter("seats");

        Integer provId = parseIntOrNull(provParam);
        Integer seats = parseIntOrNull(seatsParam);

        List<Car> filtered = new ArrayList<>();
        for (Car c : CarStore.getAllCars()) {
            if (provId != null && c.getProvinceId() != provId) continue;
            if (fuelParam != null && !fuelParam.isEmpty() && !"ALL".equals(fuelParam) && !fuelParam.equals(c.getFuelType())) continue;
            if (seats != null && c.getSeats() != seats) continue;
            filtered.add(c);
        }

        request.setAttribute("cars", filtered);
        request.setAttribute("provinces", CarStore.getProvinces());
        request.setAttribute("selectedProvinceId", provParam);
        request.setAttribute("selectedFuel", fuelParam != null ? fuelParam : "ALL");
        request.setAttribute("selectedSeats", seatsParam);
        request.getRequestDispatcher("/WEB-INF/views/public/car-list.jsp").forward(request, response);
    }

    private void handleCarDetail(HttpServletRequest request, HttpServletResponse response, String ctx)
            throws ServletException, IOException {
        Integer id = parseIntOrNull(request.getParameter("id"));
        Car car;
        if (id != null) {
            car = CarStore.findById(id);
        } else {
            List<Car> all = CarStore.getAllCars();
            car = all.isEmpty() ? null : all.get(0);
        }
        if (car == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        User user = getCurrentUser(request);
        boolean isLoggedIn = (user != null);
        boolean isSelfOwner = isLoggedIn && user.getId() == car.getOwnerId();
        boolean phoneVerified = isLoggedIn && user.isPhoneVerified();

        LocalDateTime nowPlus2h = LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0);
        LocalDateTime tomorrowPlus2h = nowPlus2h.plusDays(1);
        RentalStore.PriceBreakdown samplePrice = RentalStore.calculatePrice(
                car, nowPlus2h, tomorrowPlus2h, true, false, 0);

        request.setAttribute("car", car);
        request.setAttribute("isLoggedIn", isLoggedIn);
        request.setAttribute("isSelfOwner", isSelfOwner);
        request.setAttribute("phoneVerified", phoneVerified);
        request.setAttribute("sampleBaseAmount", samplePrice.baseAmount);
        request.setAttribute("sampleDiscountAmount", samplePrice.discountAmount);
        request.setAttribute("sampleTotalAmount", samplePrice.totalAmount);
        request.setAttribute("sampleDepositRequired", samplePrice.depositRequired);
        request.getRequestDispatcher("/WEB-INF/views/public/car-detail.jsp").forward(request, response);
    }

    private void handleConfirmDeliveryStep(HttpServletRequest request, HttpServletResponse response,
                                           User user, String ctx) throws ServletException, IOException {
        Integer carId = parseIntOrNull(request.getParameter("carId"));
        Car car = (carId != null) ? CarStore.findById(carId) : null;
        if (car == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        String error = validateBasicBooking(user, car, request.getParameter("startDate"), request.getParameter("endDate"));
        if (error != null) {
            forwardBackToDetailWithError(request, response, user, car, error);
            return;
        }

        LocalDateTime start = LocalDateTime.parse(request.getParameter("startDate"));
        LocalDateTime end = LocalDateTime.parse(request.getParameter("endDate"));
        String paymentPlan = normalizePaymentPlan(request.getParameter("paymentPlan"));
        boolean includeInsurance = "1".equals(request.getParameter("includeInsurance"));

        RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(car, start, end, includeInsurance, false, 0);
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy");

        String ownerAddress = buildOwnerAddress(car);

        request.setAttribute("car", car);
        request.setAttribute("ownerAddress", ownerAddress);
        request.setAttribute("startDateRaw", request.getParameter("startDate"));
        request.setAttribute("endDateRaw", request.getParameter("endDate"));
        request.setAttribute("startDateDisplay", start.format(fmt));
        request.setAttribute("endDateDisplay", end.format(fmt));
        request.setAttribute("paymentPlan", paymentPlan);
        request.setAttribute("includeInsurance", includeInsurance);
        request.setAttribute("days", pb.days);
        request.setAttribute("baseAmount", pb.baseAmount);
        request.setAttribute("discountAmount", pb.discountAmount);
        request.setAttribute("insuranceAmount", pb.insuranceAmount);
        request.setAttribute("subtotalWithoutDelivery", pb.totalAmount);
        // THÊM: kmEstimate để JSP tính phí giao xe động
        Integer kmParsed = parseIntOrNull(request.getParameter("kmEstimate"));
        request.setAttribute("kmEstimate", kmParsed != null ? kmParsed : 5);

        request.getRequestDispatcher("/WEB-INF/views/public/rental-confirm.jsp").forward(request, response);
    }

    private void handleCreateBooking(HttpServletRequest request, HttpServletResponse response,
                                     User user, String ctx) throws ServletException, IOException {
        Integer carId = parseIntOrNull(request.getParameter("carId"));
        Car car = (carId != null) ? CarStore.findById(carId) : null;
        if (car == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        String error = validateBasicBooking(user, car, request.getParameter("startDate"), request.getParameter("endDate"));
        if (error != null) {
            forwardBackToDetailWithError(request, response, user, car, error);
            return;
        }

        LocalDateTime start = LocalDateTime.parse(request.getParameter("startDate"));
        LocalDateTime end = LocalDateTime.parse(request.getParameter("endDate"));
        String paymentPlan = normalizePaymentPlan(request.getParameter("paymentPlan"));
        String deliveryMode = "HOME_DELIVERY".equals(request.getParameter("deliveryMode")) ? "HOME_DELIVERY" : "SELF_PICKUP";
        String deliveryAddress = request.getParameter("deliveryAddress") != null ? request.getParameter("deliveryAddress").trim() : "";
        boolean includeInsurance = "1".equals(request.getParameter("includeInsurance"));

        int kmEstimate = 0;
        if ("HOME_DELIVERY".equals(deliveryMode)) {
            if (deliveryAddress.isEmpty()) {
                request.setAttribute("confirmError", "Vui lòng nhập địa chỉ giao xe và bấm tính quãng đường trên bản đồ.");
                handleConfirmDeliveryStep(request, response, user, ctx);
                return;
            }

            String ownerAddrQuery = buildOwnerAddress(car) + ", Việt Nam";
            double[] ownerCoord = geocodeAddress(ownerAddrQuery);
            double[] customerCoord = parseLatLon(request.getParameter("deliveryLat"), request.getParameter("deliveryLng"));
            if (customerCoord == null) {
                String customerQuery = deliveryAddress.toLowerCase(Locale.ROOT).contains("việt nam")
                        ? deliveryAddress
                        : deliveryAddress + ", " + car.getProvinceName() + ", Việt Nam";
                customerCoord = geocodeAddress(customerQuery);
            }

            if (ownerCoord == null || customerCoord == null) {
                request.setAttribute("confirmError", "Không xác định được tọa độ địa chỉ giao xe trên bản đồ. Vui lòng ghi rõ số nhà/tên đường, quận/huyện hoặc chấm trực tiếp lên bản đồ.");
                handleConfirmDeliveryStep(request, response, user, ctx);
                return;
            }

            double distanceKm = fetchRoadDistanceKm(ownerCoord[0], ownerCoord[1], customerCoord[0], customerCoord[1]);
            if (distanceKm <= 0) {
                distanceKm = haversineKm(ownerCoord[0], ownerCoord[1], customerCoord[0], customerCoord[1]) * 1.25;
            }
            if (distanceKm > 150.0) {
                request.setAttribute("confirmError", String.format(Locale.US,
                        "Khoảng cách giao xe tính được là %.1f km (vượt quá giới hạn giao xe tối đa 150 km). Vui lòng chọn địa chỉ gần hơn hoặc tự tới lấy xe.", distanceKm));
                handleConfirmDeliveryStep(request, response, user, ctx);
                return;
            }

            kmEstimate = Math.max(1, (int) Math.ceil(distanceKm));
        } else {
            deliveryAddress = "";
            kmEstimate = 0;
        }

        if ("AT_PICKUP".equals(paymentPlan)) {
            // ĐÃ SỬA: truyền đúng thứ tự tham số theo signature mới
            RentalOrder order = null;
            try {
                order = RentalStore.createOrder(user, car, start, end,
                        paymentPlan, deliveryMode, deliveryAddress, null, null,
                        null, "CASH_AT_PICKUP", 0L);
            } catch (Exception e) {
                System.err.println("[CarRentalServlet] createOrder (AT_PICKUP) failed: " + e.getMessage());
            }

            if (order == null) {
                request.setAttribute("bookingError", "Không thể tạo đơn thuê. Vui lòng thử lại sau ít phút.");
                forwardBackToDetailWithError(request, response, user, car,
                        "Không thể tạo đơn thuê. Vui lòng thử lại sau ít phút.");
                return;
            }

            Invoice latestInv = order.getInvoices().get(order.getInvoices().size() - 1);
            NotificationStore.push(
                    user.getId(),
                    "Đặt xe thành công #" + order.getOrderCode(),
                    "Bạn đã đặt " + car.getName() + " (Tới nơi mới thanh toán). Chờ chủ xe duyệt lịch.",
                    "/invoice?code=" + latestInv.getInvoiceCode()
            );
            NotificationStore.push(
                    car.getOwnerId(),
                    "Có đơn mới chờ duyệt #" + order.getOrderCode(),
                    "Khách " + user.getFullName() + " đặt " + car.getName()
                            + " (" + ("HOME_DELIVERY".equals(deliveryMode) ? "Giao tận nơi " + kmEstimate + " km" : "Khách tự tới lấy xe") + ").",
                    "/owner/dashboard"
            );
            response.sendRedirect(ctx + "/invoice?code=" + latestInv.getInvoiceCode() + "&created=1");
            return;
        }

        Map<String, Object> draft = new HashMap<>();
        draft.put("carId", car.getId());
        draft.put("start", start);
        draft.put("end", end);
        draft.put("paymentPlan", paymentPlan);
        draft.put("deliveryMode", deliveryMode);
        draft.put("deliveryAddress", deliveryAddress);
        draft.put("includeInsurance", includeInsurance);
        draft.put("kmEstimate", kmEstimate);
        request.getSession(true).setAttribute("PENDING_CHECKOUT", draft);

        response.sendRedirect(ctx + "/rental/checkout");
    }

    private String buildOwnerAddress(Car car) {
        String d = car.getDistrictName() != null ? car.getDistrictName().trim() : "";
        String p = car.getProvinceName() != null ? car.getProvinceName().trim() : "";
        if (!d.isEmpty() && !p.isEmpty()) return d + ", " + p;
        return !p.isEmpty() ? p : d;
    }

    private double[] geocodeAddress(String address) {
        try {
            String q = URLEncoder.encode(address, StandardCharsets.UTF_8);
            String url = "https://nominatim.openstreetmap.org/search?format=json&limit=1&countrycodes=vn&q=" + q;
            HttpRequest req = HttpRequest.newBuilder(URI.create(url))
                    .timeout(Duration.ofSeconds(6))
                    .header("User-Agent", "XanhDi-WebApp/1.0 (hotro@xanhdi.vn)")
                    .GET()
                    .build();
            HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (res.statusCode() != 200) return null;

            String body = res.body();
            Matcher mLat = LAT_PATTERN.matcher(body);
            Matcher mLon = LON_PATTERN.matcher(body);
            if (mLat.find() && mLon.find()) {
                return new double[]{Double.parseDouble(mLat.group(1)), Double.parseDouble(mLon.group(1))};
            }
        } catch (Exception e) {
            System.err.println("[CarRentalServlet] geocodeAddress failed: " + e.getMessage());
        }
        return null;
    }

    private double fetchRoadDistanceKm(double lat1, double lon1, double lat2, double lon2) {
        try {
            String url = String.format(Locale.US,
                    "https://router.project-osrm.org/route/v1/driving/%.6f,%.6f;%.6f,%.6f?overview=false",
                    lon1, lat1, lon2, lat2);
            HttpRequest req = HttpRequest.newBuilder(URI.create(url))
                    .timeout(Duration.ofSeconds(6))
                    .header("User-Agent", "XanhDi-WebApp/1.0")
                    .GET()
                    .build();
            HttpResponse<String> res = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (res.statusCode() != 200) return -1;

            Matcher m = DIST_PATTERN.matcher(res.body());
            if (m.find()) {
                return Double.parseDouble(m.group(1)) / 1000.0;
            }
        } catch (Exception e) {
            System.err.println("[CarRentalServlet] fetchRoadDistanceKm failed: " + e.getMessage());
        }
        return -1;
    }

    private double haversineKm(double lat1, double lon1, double lat2, double lon2) {
        double R = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1);
        double dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLon / 2) * Math.sin(dLon / 2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    private double[] parseLatLon(String latStr, String lonStr) {
        try {
            if (latStr == null || lonStr == null || latStr.isBlank() || lonStr.isBlank()) return null;
            double lat = Double.parseDouble(latStr.trim());
            double lon = Double.parseDouble(lonStr.trim());
            if (lat < 8 || lat > 24 || lon < 102 || lon > 110) return null;
            return new double[]{lat, lon};
        } catch (Exception e) {
            return null;
        }
    }

    private String validateBasicBooking(User user, Car car, String startStr, String endStr) {
        if (user.getId() == car.getOwnerId()) {
            return "Bạn không thể tự đặt thuê xe của chính tài khoản chủ xe này.";
        }
        if (!user.isPhoneVerified()) {
            return "Tài khoản chưa xác thực số điện thoại OTP.";
        }
        if (startStr == null || endStr == null) {
            return "Vui lòng chọn đầy đủ ngày giờ nhận xe và trả xe.";
        }
        try {
            LocalDateTime start = LocalDateTime.parse(startStr);
            LocalDateTime end = LocalDateTime.parse(endStr);
            if (start.isBefore(LocalDateTime.now().plusHours(1))) {
                return "Thời gian nhận xe cần cách hiện tại tối thiểu 1 giờ để chuẩn bị xe.";
            }
            if (!end.isAfter(start.plusHours(4))) {
                return "Thời gian thuê tối thiểu là 4 giờ.";
            }
            if (RentalStore.hasScheduleConflict(car.getId(), start, end)) {
                return "Khung giờ này đã có lịch đặt hoặc thời gian đệm (2 giờ) sạc pin/vệ sinh. Vui lòng chọn khung giờ khác.";
            }
        } catch (Exception e) {
            return "Vui lòng chọn đầy đủ ngày giờ nhận xe và trả xe hợp lệ.";
        }
        return null;
    }

    private void forwardBackToDetailWithError(HttpServletRequest request, HttpServletResponse response,
                                              User user, Car car, String error) throws ServletException, IOException {
        RentalStore.PriceBreakdown samplePrice = RentalStore.calculatePrice(
                car, LocalDateTime.now().plusHours(2), LocalDateTime.now().plusDays(1).plusHours(2), true, false, 0);
        request.setAttribute("bookingError", error);
        request.setAttribute("car", car);
        request.setAttribute("isLoggedIn", true);
        request.setAttribute("isSelfOwner", user.getId() == car.getOwnerId());
        request.setAttribute("phoneVerified", user.isPhoneVerified());
        request.setAttribute("sampleBaseAmount", samplePrice.baseAmount);
        request.setAttribute("sampleDiscountAmount", samplePrice.discountAmount);
        request.setAttribute("sampleTotalAmount", samplePrice.totalAmount);
        request.setAttribute("sampleDepositRequired", samplePrice.depositRequired);
        request.getRequestDispatcher("/WEB-INF/views/public/car-detail.jsp").forward(request, response);
    }

    private String normalizePaymentPlan(String paymentPlan) {
        if ("FULL".equals(paymentPlan) || "DEPOSIT".equals(paymentPlan) || "AT_PICKUP".equals(paymentPlan)) {
            return paymentPlan;
        }
        return "DEPOSIT";
    }

    private void handleInvoiceView(HttpServletRequest request, HttpServletResponse response, String ctx)
            throws ServletException, IOException {
        User currentUser = getCurrentUser(request);
        if (currentUser == null) {
            response.sendRedirect(ctx + "/login");
            return;
        }

        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        // ĐÃ SỬA: chỉ tìm trong đơn của chính user (customer hoặc owner), bỏ fallback nguy hiểm
        RentalOrder foundOrder = null;
        Invoice foundInv = null;

        for (RentalOrder o : RentalStore.findByCustomerId(currentUser.getId())) {
            for (Invoice inv : o.getInvoices()) {
                if (code.equals(inv.getInvoiceCode())) {
                    foundOrder = o;
                    foundInv = inv;
                    break;
                }
            }
            if (foundInv != null) break;
        }

        if (foundInv == null) {
            for (RentalOrder o : RentalStore.findByOwnerId(currentUser.getId())) {
                for (Invoice inv : o.getInvoices()) {
                    if (code.equals(inv.getInvoiceCode())) {
                        foundOrder = o;
                        foundInv = inv;
                        break;
                    }
                }
                if (foundInv != null) break;
            }
        }

        if (foundInv == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        request.setAttribute("invoice", foundInv);
        request.setAttribute("order", foundOrder);
        request.getRequestDispatcher("/WEB-INF/views/public/invoice.jsp").forward(request, response);
    }

    private User getCurrentUser(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return (s != null) ? (User) s.getAttribute("currentUser") : null;
    }

    private Integer parseIntOrNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        try {
            return Integer.parseInt(val.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}