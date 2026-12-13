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
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(
    name = "CarRentalServlet",
    urlPatterns = {"/cars", "/car/detail", "/rental/confirm", "/rental/book", "/customer/rentals", "/invoice"}
)
public class CarRentalServlet extends HttpServlet {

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
        }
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
            if ("cancelBeforeApprove".equals(action) && orderCode != null && !orderCode.trim().isEmpty()) {
                String refundDest = request.getParameter("refundDestination");
                String reason = request.getParameter("cancelReason");
                boolean ok = RentalStore.customerCancelBeforeApprove(orderCode.trim(), user.getId(), refundDest, reason);
                response.sendRedirect(ctx + "/customer/rentals?cancelled=" + (ok ? "1" : "0"));
                return;
            }
            response.sendRedirect(ctx + "/customer/rentals");
        }
    }

    private void handleCarList(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String provParam = request.getParameter("provinceId");
        HttpSession locSession = request.getSession(false);

        if ((provParam == null || provParam.trim().isEmpty()) && locSession != null) {
            Integer savedPid = (Integer) locSession.getAttribute("USER_PROVINCE_ID");
            if (savedPid != null && savedPid > 0) {
                provParam = String.valueOf(savedPid);
            }
        }
        if ("0".equals(provParam) || "ALL".equalsIgnoreCase(provParam)) {
            provParam = null;
        }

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
        List<Car> allCars = CarStore.getAllCars();
        Car car = (id != null) ? CarStore.findById(id) : (allCars.isEmpty() ? null : allCars.get(0));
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

        LocalDateTime start;
        LocalDateTime end;
        try {
            start = LocalDateTime.parse(request.getParameter("startDate"));
            end = LocalDateTime.parse(request.getParameter("endDate"));
        } catch (DateTimeParseException ex) {
            forwardBackToDetailWithError(request, response, user, car, "Định dạng ngày giờ nhận hoặc trả xe không hợp lệ.");
            return;
        }

        String paymentPlan = normalizePaymentPlan(request.getParameter("paymentPlan"));
        String deliveryMode = "HOME_DELIVERY".equals(request.getParameter("deliveryMode")) ? "HOME_DELIVERY" : "SELF_PICKUP";
        boolean includeInsurance = "1".equals(request.getParameter("includeInsurance"));

        RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(car, start, end, includeInsurance, false, 0);
        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy");

        request.setAttribute("car", car);
        request.setAttribute("startDateRaw", request.getParameter("startDate"));
        request.setAttribute("endDateRaw", request.getParameter("endDate"));
        request.setAttribute("startDateDisplay", start.format(fmt));
        request.setAttribute("endDateDisplay", end.format(fmt));
        request.setAttribute("paymentPlan", paymentPlan);
        request.setAttribute("deliveryMode", deliveryMode);
        request.setAttribute("includeInsurance", includeInsurance);
        request.setAttribute("days", pb.days);
        request.setAttribute("baseAmount", pb.baseAmount);
        request.setAttribute("discountAmount", pb.discountAmount);
        request.setAttribute("insuranceAmount", pb.insuranceAmount);
        request.setAttribute("subtotalWithoutDelivery", pb.totalAmount);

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

        LocalDateTime start;
        LocalDateTime end;
        try {
            start = LocalDateTime.parse(request.getParameter("startDate"));
            end = LocalDateTime.parse(request.getParameter("endDate"));
        } catch (DateTimeParseException ex) {
            forwardBackToDetailWithError(request, response, user, car, "Định dạng ngày giờ nhận hoặc trả xe không hợp lệ.");
            return;
        }

        String paymentPlan = normalizePaymentPlan(request.getParameter("paymentPlan"));
        String deliveryMode = "HOME_DELIVERY".equals(request.getParameter("deliveryMode")) ? "HOME_DELIVERY" : "SELF_PICKUP";
        String deliveryAddress = request.getParameter("deliveryAddress") != null ? request.getParameter("deliveryAddress").trim() : "";
        boolean includeInsurance = "1".equals(request.getParameter("includeInsurance"));

        int kmEstimate = 0;
        if ("HOME_DELIVERY".equals(deliveryMode)) {
            Integer kmParsed = parseIntOrNull(request.getParameter("kmEstimate"));
            kmEstimate = (kmParsed != null) ? Math.max(1, Math.min(100, kmParsed)) : 5;
            if (deliveryAddress.isEmpty()) {
                request.setAttribute("confirmError", "Vui lòng nhập địa chỉ giao xe cụ thể khi chọn Giao xe tận nơi.");
                handleConfirmDeliveryStep(request, response, user, ctx);
                return;
            }
        } else {
            deliveryAddress = "";
            kmEstimate = 0;
        }

        if ("AT_PICKUP".equals(paymentPlan)) {
            String idNumber = (user.getIdNumber() != null && !user.getIdNumber().trim().isEmpty())
                    ? user.getIdNumber().trim() : "Đã xác thực";
            String licenseNo = (user.getLicenseNumber() != null && !user.getLicenseNumber().trim().isEmpty())
                    ? user.getLicenseNumber().trim() : "Đã xác thực";

            RentalOrder order;
            try {
                order = RentalStore.createOrder(
                        user, car, start, end, deliveryMode, deliveryAddress, paymentPlan,
                        idNumber, licenseNo, "CASH_AT_PICKUP", null, 0L,
                        includeInsurance, kmEstimate);
            } catch (IllegalStateException | IllegalArgumentException ex) {
                forwardBackToDetailWithError(request, response, user, car, ex.getMessage());
                return;
            }

            if (order == null || order.getInvoices().isEmpty()) {
                forwardBackToDetailWithError(request, response, user, car,
                        "Không thể khởi tạo đơn đặt xe lúc này. Vui lòng thử lại sau ít phút.");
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
                    "Khách " + user.getFullName() + " đặt " + car.getName() + " (" + ("HOME_DELIVERY".equals(deliveryMode) ? "Giao tận nơi " + kmEstimate + "km" : "Khách tự lấy xe") + ").",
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

    private String validateBasicBooking(User user, Car car, String startStr, String endStr) {
        if (user.getId() == car.getOwnerId()) {
            return "Bạn không thể tự đặt thuê xe của chính tài khoản chủ xe này.";
        }
        if (!user.isPhoneVerified()) {
            return "Tài khoản chưa xác thực số điện thoại OTP.";
        }
        if (startStr == null || endStr == null || startStr.trim().isEmpty() || endStr.trim().isEmpty()) {
            return "Vui lòng chọn đầy đủ ngày giờ nhận xe và trả xe hợp lệ.";
        }
        try {
            LocalDateTime start = LocalDateTime.parse(startStr.trim());
            LocalDateTime end = LocalDateTime.parse(endStr.trim());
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
        String code = request.getParameter("code");
        if (code == null || code.trim().isEmpty()) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        String trimmedCode = code.trim();
        RentalOrder foundOrder = RentalStore.findByInvoiceCode(trimmedCode);
        if (foundOrder == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        User user = getCurrentUser(request);
        if (user != null) {
            String role = user.getRole();
            boolean isStaff = "ADMIN".equals(role) || "OPERATOR".equals(role) || "SUPPORT".equals(role);
            boolean isParticipant = (foundOrder.getCustomerId() == user.getId())
                    || (foundOrder.getOwnerId() == user.getId());
            if (!isStaff && !isParticipant) {
                response.sendRedirect(ctx + "/cars");
                return;
            }
        }

        Invoice foundInv = null;
        for (Invoice inv : foundOrder.getInvoices()) {
            if (trimmedCode.equals(inv.getInvoiceCode())) {
                foundInv = inv;
                break;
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