package com.datvathuexe.controller;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "RideServlet", urlPatterns = {"/ride/book", "/ride/detail", "/customer/rides"})
public class RideServlet extends HttpServlet {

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

    private void handleDriverList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String province = trimSafe(request.getParameter("province"));
        HttpSession locSession = request.getSession(false);

        // Tự động lọc đúng khu vực khách đã định vị/chọn nếu URL không truyền tỉnh khác
        if (province.isEmpty() && locSession != null) {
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
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) tripType = "ONE_WAY";

        int distanceKm = Math.max(2, parseIntOrDefault(request.getParameter("distanceKm"), 18));
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"),
                LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0).withNano(0));

        // ĐÃ SỬA: List<Map<String, Object>> thay vì List>
        List<Map<String, Object>> availableCards = new ArrayList<>();
        List<Map<String, Object>> busyCards = new ArrayList<>();

        for (DriverProfile d : DriverStore.getAll()) {
            if (!province.isEmpty() && !province.equals(d.getProvinceName())) continue;
            if (!vehicleClass.isEmpty() && !"ALL".equals(vehicleClass)) {
                if ("EV_5".equals(vehicleClass) && !(d.isElectric() && d.getSeats() == 5)) continue;
                if ("EV_7".equals(vehicleClass) && !(d.isElectric() && d.getSeats() == 7)) continue;
                if ("GAS_5".equals(vehicleClass) && !(!d.isElectric() && d.getSeats() == 5)) continue;
                if ("GAS_7".equals(vehicleClass) && !(!d.isElectric() && d.getSeats() == 7)) continue;
            }

            RideStore.FeasibilityResult feas = RideStore.checkFeasibility(d.getId(), tripType, distanceKm, pickupTime);
            RideStore.FareBreakdown fare = RideStore.calculateFare(tripType, d.getVehicleClass(), distanceKm);

            Map<String, Object> card = new HashMap<>();
            card.put("driver", d);
            card.put("feasibility", feas);
            card.put("fare", fare);
            card.put("busyCount", RideStore.getBusySlotsForDriver(d.getId()).size());

            if (feas.isFeasible()) availableCards.add(card);
            else busyCards.add(card);
        }

        // Ưu tiên tài xế sẵn sàng + độ chuyên cần cao lên đầu
        availableCards.sort((a, b) -> {
            DriverProfile da = (DriverProfile) a.get("driver");
            DriverProfile db = (DriverProfile) b.get("driver");
            return Integer.compare(db.getDiligenceScore(), da.getDiligenceScore());
        });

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
        // Nếu có lỗi khi submit, driverId cũ vẫn được truyền qua request
        int driverId = parseIntOrDefault(request.getParameter("driverId"), 2);
        DriverProfile driver = DriverStore.findById(driverId);
        if (driver == null) {
            response.sendRedirect(ctx + "/ride/book");
            return;
        }

        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) tripType = "ONE_WAY";
        int distanceKm = Math.max(2, parseIntOrDefault(request.getParameter("distanceKm"), 18));
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"),
                LocalDateTime.now().plusHours(2).withMinute(0).withSecond(0).withNano(0));

        RideStore.FeasibilityResult feas = RideStore.checkFeasibility(driver.getId(), tripType, distanceKm, pickupTime);
        RideStore.FareBreakdown fare = RideStore.calculateFare(tripType, driver.getVehicleClass(), distanceKm);

        request.setAttribute("driver", driver);
        request.setAttribute("busySlots", RideStore.getBusySlotsForDriver(driver.getId()));
        request.setAttribute("feasibility", feas);
        request.setAttribute("fare", fare);
        request.setAttribute("vouchers", VoucherStore.getAll());
        request.setAttribute("selectedTripType", tripType);
        request.setAttribute("selectedKm", distanceKm);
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

        String tripType = trimSafe(request.getParameter("tripType"));
        if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) tripType = "ONE_WAY";

        String pickupAddress = trimSafe(request.getParameter("pickupAddress"));
        String dropoffAddress = trimSafe(request.getParameter("dropoffAddress"));
        String note = trimSafe(request.getParameter("note"));
        int distanceKm = Math.max(2, parseIntOrDefault(request.getParameter("distanceKm"), 18));
        LocalDateTime pickupTime = parseTimeOrDefault(request.getParameter("pickupTime"), null);

        if (pickupAddress.isEmpty() || dropoffAddress.isEmpty() || pickupTime == null) {
            request.setAttribute("rideError", "Vui lòng nhập đầy đủ điểm đón, điểm đến và thời gian đón.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }
        if (pickupTime.isBefore(LocalDateTime.now().plusMinutes(30))) {
            request.setAttribute("rideError", "Thời gian đón cần cách hiện tại tối thiểu 30 phút để tài xế di chuyển.");
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        RideStore.FeasibilityResult feas = RideStore.checkFeasibility(driver.getId(), tripType, distanceKm, pickupTime);
        if (!feas.isFeasible()) {
            request.setAttribute("rideError", feas.getReason());
            handleDriverDetail(request, response, user, ctx);
            return;
        }

        String paymentMethod = request.getParameter("paymentMethod");
        if (!"WALLET".equals(paymentMethod) && !"BANK".equals(paymentMethod)) paymentMethod = "CASH";

        String voucherCode = trimSafe(request.getParameter("voucherCode")).toUpperCase();
        RideStore.FareBreakdown fb = RideStore.calculateFare(tripType, driver.getVehicleClass(), distanceKm);

        long voucherDiscount = 0L;
        if (!voucherCode.isEmpty()) {
            if ("CASH".equals(paymentMethod)) {
                request.setAttribute("rideError", "Voucher chỉ áp dụng khi thanh toán qua Ví XanhDi hoặc Ngân hàng / VietQR.");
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
        
        // Xử lý thanh toán ví (Có cơ chế rollback nếu tạo chuyến thất bại)
        boolean walletPaid = false;
        if ("WALLET".equals(paymentMethod) && finalFare > 0) {
            walletPaid = WalletStore.payFromWallet(user.getId(), finalFare, "NEW_RIDE",
                    "Đặt đích danh " + driver.getShortName() + " (" + pickupAddress + " → " + dropoffAddress + ")");
            if (!walletPaid) {
                request.setAttribute("rideError", "Số dư Ví XanhDi không đủ ("
                        + String.format("%,d", WalletStore.getAvailableBalance(user.getId()))
                        + "đ). Vui lòng nạp thêm hoặc chọn Tiền mặt / VietQR.");
                handleDriverDetail(request, response, user, ctx);
                return;
            }
        }

               try {
            // ĐÃ SỬA: Nhận kiểu dữ liệu là RideBooking thay vì boolean
            com.datvathuexe.model.RideBooking created = RideStore.createDirectRide(
                    user, driver, tripType, pickupAddress, dropoffAddress,
                    distanceKm, pickupTime, paymentMethod, voucherCode, voucherDiscount, note);
            
            if (created == null) {
                throw new IllegalStateException("Không thể lưu chuyến đi vào hệ thống.");
            }
            
            // Tạo thành công
            response.sendRedirect(ctx + "/customer/rides?created=1");
            
        } catch (Exception e) {
            // Nếu có lỗi tạo chuyến, tiến hành hoàn tiền ví
            if (walletPaid) {
                WalletStore.refundToWallet(user.getId(), finalFare, "ROLLBACK_RIDE", 
                        "Hoàn tiền do lỗi tạo chuyến đi: " + e.getMessage());
            }
            request.setAttribute("rideError", "Có lỗi xảy ra khi tạo chuyến: " + e.getMessage());
            handleDriverDetail(request, response, user, ctx);
        }
    }

    private User getCurrentUser(HttpServletRequest request) {
        HttpSession s = request.getSession(false);
        return (s != null) ? (User) s.getAttribute("currentUser") : null;
    }

    private int parseIntOrDefault(String val, int def) {
        if (val == null || val.trim().isEmpty()) return def;
        try { return Integer.parseInt(val.trim()); } catch (Exception e) { return def; }
    }

    private LocalDateTime parseTimeOrDefault(String val, LocalDateTime def) {
        if (val == null || val.trim().isEmpty()) return def;
        try { return LocalDateTime.parse(val.trim()); } catch (Exception e) { return def; }
    }

    private String trimSafe(String s) {
        return s == null ? "" : s.trim();
    }
}