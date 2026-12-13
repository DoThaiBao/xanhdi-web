package com.datvathuexe.controller;

import com.datvathuexe.dao.DriverDutyDAO;
import com.datvathuexe.dao.DriverVehiclePhotoDAO;
import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.RouteValidator;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "RideServlet", urlPatterns = {"/ride/book", "/ride/detail", "/ride/route-check", "/customer/rides"})
public class RideServlet extends HttpServlet {

    private final DriverDutyDAO driverDutyDAO = new DriverDutyDAO();
    private final DriverVehiclePhotoDAO driverVehiclePhotoDAO = new DriverVehiclePhotoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();
        User user = getCurrentUser(request);

        if ("/ride/book".equals(path)) {
            handleDriverList(request, response);
            return;
        }

        if ("/ride/detail".equals(path)) {
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        if ("/ride/route-check".equals(path)) {
            handleRouteCheckApi(request, response);
            return;
        }

        if ("/customer/rides".equals(path)) {
            if (user == null) {
                response.sendRedirect(ctx + "/login");
                return;
            }
            request.setAttribute("rides", RideStore.findByCustomerId(user.getId()));
            request.getRequestDispatcher("/WEB-INF/views/customer/rides.jsp").forward(request, response);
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

        if ("/ride/detail".equals(path)) {
            handleDirectBooking(request, response, user, ctx);
            return;
        }

        if ("/customer/rides".equals(path)) {
            String action = request.getParameter("action");
            String rideCode = request.getParameter("rideCode");
            if ("cancelBeforeAccept".equals(action)) {
                RideBooking target = RideStore.findByCode(rideCode);
                if (target != null && target.getCustomerId() == user.getId()
                        && !"PENDING_DRIVER".equals(target.getStatus())) {
                    response.sendRedirect(ctx + "/customer/rides?cancelled=locked");
                    return;
                }
                String refundDest = request.getParameter("refundDestination");
                String reason = request.getParameter("cancelReason");
                boolean ok = RideStore.customerCancelBeforeAccept(rideCode, user.getId(), refundDest, reason);
                response.sendRedirect(ctx + "/customer/rides?cancelled=" + (ok ? "1" : "0"));
                return;
            }
            if ("rateDriver".equals(action)) {
                int stars = parseIntOrDefault(request.getParameter("stars"), 5);
                String comment = trimSafe(request.getParameter("comment"));
                boolean ok = RideStore.rateDriver(rideCode, user.getId(), stars, comment);
                response.sendRedirect(ctx + "/customer/rides?rated=" + (ok ? "1" : "0"));
                return;
            }
            response.sendRedirect(ctx + "/customer/rides");
            return;
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    private void handleRouteCheckApi(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        DriverProfile driver = DriverStore.findById(driverId);
        if (driver == null) {
            out.print("{\"valid\":false,\"error\":\"Không tìm thấy thông tin tài xế.\"}");
            return;
        }

        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) {
            tripType = "ONE_WAY";
        }

        Double pickupLat = parseDoubleOrNull(request.getParameter("pickupLat"));
        Double pickupLng = parseDoubleOrNull(request.getParameter("pickupLng"));
        Double dropoffLat = parseDoubleOrNull(request.getParameter("dropoffLat"));
        Double dropoffLng = parseDoubleOrNull(request.getParameter("dropoffLng"));

        RouteValidator.RouteCheckResult route = RouteValidator.validateAndMeasure(
                pickupLat, pickupLng, dropoffLat, dropoffLng, driver.getProvinceName());

        if (!route.isValid()) {
            out.print("{\"valid\":false,\"error\":\"" + escapeJson(route.getErrorMessage()) + "\"}");
            return;
        }

        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"),
                LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0).withNano(0));

        boolean timeValid = !pickupTime.isBefore(LocalDateTime.now().plusMinutes(30));
        RideStore.FeasibilityResult feas = RideStore.checkFeasibility(driver.getId(), tripType, route.getDistanceKm(), pickupTime);
        RideStore.FareBreakdown fare = RideStore.calculateFare(tripType, driver.getVehicleClass(), route.getDistanceKm());

        boolean canBook = timeValid && feas.isFeasible();
        String blockReason = "";
        if (!timeValid) {
            blockReason = "Thời gian đón cần cách hiện tại tối thiểu 30 phút để tài xế di chuyển.";
        } else if (!feas.isFeasible()) {
            blockReason = feas.getReason();
        }

        StringBuilder json = new StringBuilder();
        json.append("{");
        json.append("\"valid\":true,");
        json.append("\"canBook\":").append(canBook).append(",");
        json.append("\"blockReason\":\"").append(escapeJson(blockReason)).append("\",");
        json.append("\"distanceKm\":").append(route.getDistanceKm()).append(",");
        json.append("\"exactKm\":").append(route.getExactKm()).append(",");
        json.append("\"durationMinutes\":").append(route.getDurationMinutes()).append(",");
        json.append("\"baseFare\":").append(fare.baseFare).append(",");
        json.append("\"evDiscount\":").append(fare.evDiscount).append(",");
        json.append("\"subtotal\":").append(fare.subtotalBeforeVoucher);
        json.append("}");
        out.print(json.toString());
    }

    private void handleDriverList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String rawProvince = request.getParameter("province");
        String province = trimSafe(rawProvince);
        HttpSession locSession = request.getSession(false);

        if (rawProvince == null && locSession != null) {
            String savedProv = (String) locSession.getAttribute("USER_PROVINCE_NAME");
            if (savedProv != null && !savedProv.trim().isEmpty()) {
                province = savedProv.trim();
            }
        }
        if ("ALL".equalsIgnoreCase(province)) {
            province = "";
        }

        String vehicleClass = trimSafe(request.getParameter("vehicleClass"));
        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) {
            tripType = "ONE_WAY";
        }

        int distanceKm = Math.max(2, parseIntOrDefault(request.getParameter("distanceKm"), 18));
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"),
                LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0).withNano(0));

        List<DriverProfile> allDrivers = DriverStore.getAll();
        
        // ĐÃ SỬA LỖI BIÊN DỊCH TẠI ĐÂY
        List<Map<String, Object>> availableCards = new ArrayList<>();
        List<Map<String, Object>> busyCards = new ArrayList<>();

        for (DriverProfile d : allDrivers) {
            boolean isOnline = driverDutyDAO.getMarketState(d.getId()).isOnline();
            d.setOnline(isOnline);

            if (!province.isEmpty() && !matchesProvince(province, d.getProvinceName())) {
                continue;
            }
            if (!vehicleClass.isEmpty() && !"ALL".equals(vehicleClass)) {
                if ("EV_5".equals(vehicleClass) && !(d.isElectric() && d.getSeats() == 5)) continue;
                if ("EV_7".equals(vehicleClass) && !(d.isElectric() && d.getSeats() == 7)) continue;
                if ("GAS_5".equals(vehicleClass) && !(!d.isElectric() && d.getSeats() == 5)) continue;
                if ("GAS_7".equals(vehicleClass) && !(!d.isElectric() && d.getSeats() == 7)) continue;
            }

            d.setGalleryPhotos(driverVehiclePhotoDAO.getGalleryForCustomer(d.getId(), d.getThumbnail()));

            RideStore.FeasibilityResult feas = RideStore.checkFeasibility(d.getId(), tripType, distanceKm, pickupTime);
            RideStore.FareBreakdown fare = RideStore.calculateFare(tripType, d.getVehicleClass(), distanceKm);

            Map<String, Object> card = new HashMap<>();
            card.put("driver", d);
            card.put("feasibility", feas);
            card.put("fare", fare);
            card.put("busyCount", RideStore.getBusySlotsForDriver(d.getId()).size());

            if (feas.isFeasible()) {
                availableCards.add(card);
            } else {
                busyCards.add(card);
            }
        }

        availableCards.sort((a, b) -> {
            DriverProfile da = (DriverProfile) a.get("driver");
            DriverProfile db = (DriverProfile) b.get("driver");
            return Integer.compare(db.getDiligenceScore(), da.getDiligenceScore());
        });

        // ĐÃ SỬA LỖI BIÊN DỊCH TẠI ĐÂY
        List<Map<String, Object>> allCards = new ArrayList<>();
        allCards.addAll(availableCards);
        allCards.addAll(busyCards);

        request.setAttribute("driverCards", allCards);
        request.setAttribute("provinces", CarStore.getProvinces());
        request.setAttribute("selectedProvince", province);
        request.setAttribute("selectedVehicleClass", vehicleClass.isEmpty() ? "ALL" : vehicleClass);
        request.setAttribute("selectedTripType", tripType);
        request.setAttribute("selectedKm", distanceKm);
        request.setAttribute("selectedTimeISO", pickupTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")));
        request.getRequestDispatcher("/WEB-INF/views/public/ride-book.jsp").forward(request, response);
    }

    private void handleDriverDetail(HttpServletRequest request, HttpServletResponse response,
                                    User user, String ctx) throws ServletException, IOException {
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 2);
        DriverProfile driver = DriverStore.findById(driverId);
        if (driver == null) {
            response.sendRedirect(ctx + "/ride/book");
            return;
        }

        boolean isOnline = driverDutyDAO.getMarketState(driver.getId()).isOnline();
        driver.setOnline(isOnline);
        driver.setGalleryPhotos(driverVehiclePhotoDAO.getGalleryForCustomer(driver.getId(), driver.getThumbnail()));

        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) {
            tripType = "ONE_WAY";
        }
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"),
                LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0).withNano(0));

        request.setAttribute("driver", driver);
        request.setAttribute("busySlots", RideStore.getBusySlotsForDriver(driver.getId()));
        request.setAttribute("vouchers", VoucherStore.getAll());
        request.setAttribute("selectedTripType", tripType);
        request.setAttribute("selectedTimeISO", pickupTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")));
        request.setAttribute("isSelfDriver", user != null && user.getId() == driver.getId());
        if (user != null) {
            request.setAttribute("walletBalance", WalletStore.getAvailableBalance(user.getId()));
        }
        request.getRequestDispatcher("/WEB-INF/views/public/ride-detail.jsp").forward(request, response);
    }

    private void handleDirectBooking(HttpServletRequest request, HttpServletResponse response,
                                     User user, String ctx) throws ServletException, IOException {
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 0);
        DriverProfile driver = DriverStore.findById(driverId);
        if (driver == null) {
            response.sendRedirect(ctx + "/ride/book");
            return;
        }
        if (user.getId() == driver.getId()) {
            request.setAttribute("rideError", "Bạn không thể tự đặt chuyến xe của chính tài khoản tài xế này.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        boolean isOnline = driverDutyDAO.getMarketState(driver.getId()).isOnline();
        driver.setOnline(isOnline);

        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) {
            tripType = "ONE_WAY";
        }

        String pickupAddress = trimSafe(request.getParameter("pickupAddress"));
        String dropoffAddress = trimSafe(request.getParameter("dropoffAddress"));
        String note = trimSafe(request.getParameter("note"));
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"), null);

        Double pickupLat = parseDoubleOrNull(request.getParameter("pickupLat"));
        Double pickupLng = parseDoubleOrNull(request.getParameter("pickupLng"));
        Double dropoffLat = parseDoubleOrNull(request.getParameter("dropoffLat"));
        Double dropoffLng = parseDoubleOrNull(request.getParameter("dropoffLng"));

        if (pickupAddress.length() < 5 || dropoffAddress.length() < 5 || pickupTime == null) {
            request.setAttribute("rideError", "Vui lòng chọn đầy đủ điểm đón, điểm đến từ danh sách gợi ý và thời gian đón.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }
        if (pickupTime.isBefore(LocalDateTime.now().plusMinutes(30))) {
            request.setAttribute("rideError", "Thời gian đón cần cách hiện tại tối thiểu 30 phút để tài xế di chuyển.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        RouteValidator.RouteCheckResult route = RouteValidator.validateAndMeasure(
                pickupLat, pickupLng, dropoffLat, dropoffLng, driver.getProvinceName());
        if (!route.isValid()) {
            request.setAttribute("rideError", route.getErrorMessage());
            handleDriverDetail(request, response, user, ctx);
            return;
        }
        int distanceKm = route.getDistanceKm();

        RideStore.FeasibilityResult feas = RideStore.checkFeasibility(driver.getId(), tripType, distanceKm, pickupTime);
        if (!feas.isFeasible()) {
            request.setAttribute("rideError", feas.getReason());
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        String paymentMethod = trimSafe(request.getParameter("paymentMethod")).toUpperCase();
        if ("BANK".equals(paymentMethod)) {
            // Chặn bypass thanh toán QR: mọi giao dịch BANK/ZaloPay bắt buộc phải đi qua /api/zalopay/create -> /api/zalopay/finalize
            request.setAttribute("rideError", "Thanh toán ZaloPay QR bắt buộc phải quét mã và xác nhận qua cổng ZaloPay Sandbox. Vui lòng thử lại từ nút Đặt xe.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }
        if (!"WALLET".equals(paymentMethod)) {
            paymentMethod = "CASH";
        }

        String voucherCode = trimSafe(request.getParameter("voucherCode")).toUpperCase();
        RideStore.FareBreakdown fb = RideStore.calculateFare(tripType, driver.getVehicleClass(), distanceKm);

        long voucherDiscount = 0L;
        if (!voucherCode.isEmpty()) {
            if ("CASH".equals(paymentMethod)) {
                request.setAttribute("rideError", "Voucher chỉ áp dụng khi thanh toán qua Ví XanhDi hoặc ZaloPay QR.");
                handleDriverDetail(request, response, user, ctx);
                return;
            }
            VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                    voucherCode, paymentMethod, fb.baseFare, fb.evDiscount, fb.subtotalBeforeVoucher);
            if (!vr.valid) {
                request.setAttribute("rideError", vr.message);
                handleDriverDetail(request, response, user, ctx);
                return;
            }
            voucherDiscount = vr.discountAmount;
        }

        long finalFare = Math.max(0L, fb.subtotalBeforeVoucher - voucherDiscount);

        boolean walletPaid = false;
        if ("WALLET".equals(paymentMethod) && finalFare > 0) {
            walletPaid = WalletStore.payFromWallet(user.getId(), finalFare, "NEW_RIDE",
                    "Đặt đích danh " + driver.getShortName() + " (" + pickupAddress + " → " + dropoffAddress + ")");
            if (!walletPaid) {
                request.setAttribute("rideError", "Số dư Ví XanhDi không đủ ("
                        + String.format("%,d", WalletStore.getAvailableBalance(user.getId()))
                        + "đ). Vui lòng nạp thêm hoặc chọn Tiền mặt / ZaloPay QR.");
                handleDriverDetail(request, response, user, ctx);
                return;
            }
        }

        try {
            RideBooking created = RideStore.createDirectRide(
                    user, driver, tripType, pickupAddress, dropoffAddress,
                    distanceKm, pickupTime, paymentMethod, voucherCode, voucherDiscount, note);

            if (created == null) {
                throw new IllegalStateException("Không thể lưu chuyến đi vào hệ thống.");
            }

            response.sendRedirect(ctx + "/customer/rides?created=1");

        } catch (Exception e) {
            if (walletPaid) {
                WalletStore.refundToWallet(user.getId(), finalFare, "ROLLBACK_RIDE",
                        "Hoàn tiền do lỗi tạo chuyến đi: " + e.getMessage());
            }
            request.setAttribute("rideError", "Có lỗi xảy ra khi tạo chuyến: " + e.getMessage());
            handleDriverDetail(request, response, user, ctx);
        }
    }

    private boolean matchesProvince(String filterProv, String driverProv) {
        if (filterProv == null || filterProv.trim().isEmpty()) return true;
        if (driverProv == null) return false;
        String a = filterProv.trim().toLowerCase()
                .replace("thành phố", "").replace("tp.", "").replace("tp ", "").replace("thừa thiên", "").trim();
        String b = driverProv.trim().toLowerCase()
                .replace("thành phố", "").replace("tp.", "").replace("tp ", "").replace("thừa thiên", "").trim();
        return a.equals(b) || b.contains(a) || a.contains(b);
    }

    private User getCurrentUser(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return (s != null) ? (User) s.getAttribute("currentUser") : null;
    }

    private int parseIntOrDefault(String val, int def) {
        if (val == null || val.trim().isEmpty()) return def;
        try {
            return Integer.parseInt(val.trim());
        } catch (Exception e) {
            return def;
        }
    }

    private Double parseDoubleOrNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        try {
            return Double.parseDouble(val.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private LocalDateTime parseTimeOrDefault(String val, LocalDateTime def) {
        if (val == null || val.trim().isEmpty()) return def;
        try {
            return LocalDateTime.parse(val.trim());
        } catch (Exception e) {
            return def;
        }
    }

    private String trimSafe(String s) {
        return s == null ? "" : s.trim();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ");
    }
}