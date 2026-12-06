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
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(
    name = "CarRentalServlet",
    urlPatterns = {"/cars", "/car/detail", "/rental/book", "/customer/rentals", "/invoice"}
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

        if ("/rental/book".equals(path)) {
            handleCreateBooking(request, response, user, ctx);
            return;
        }

        if ("/customer/rentals".equals(path)) {
            String action = request.getParameter("action");
            String orderCode = request.getParameter("orderCode");

            // Khách chỉ được hủy khi Chủ xe chưa duyệt; KHÔNG được tự xác nhận thu tiền còn lại
            if ("cancelBeforeApprove".equals(action)) {
                String refundDest = request.getParameter("refundDestination");
                String reason = request.getParameter("cancelReason");
                boolean ok = RentalStore.customerCancelBeforeApprove(orderCode, user.getId(), refundDest, reason);
                response.sendRedirect(ctx + "/customer/rentals?cancelled=" + (ok ? "1" : "0"));
                return;
            }
            response.sendRedirect(ctx + "/customer/rentals");
        }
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
        Car car = (id != null) ? CarStore.findById(id) : CarStore.getAllCars().get(0);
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
        request.setAttribute("samplePrice", samplePrice);
        request.getRequestDispatcher("/WEB-INF/views/public/car-detail.jsp").forward(request, response);
    }

    private void handleCreateBooking(HttpServletRequest request, HttpServletResponse response,
                                     User user, String ctx) throws ServletException, IOException {
        Integer carId = parseIntOrNull(request.getParameter("carId"));
        Car car = (carId != null) ? CarStore.findById(carId) : null;
        if (car == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        String error = null;
        if (user.getId() == car.getOwnerId()) {
            error = "Bạn không thể tự đặt thuê xe của chính tài khoản chủ xe này.";
        } else if (!user.isPhoneVerified()) {
            error = "Tài khoản chưa xác thực số điện thoại OTP.";
        }

        LocalDateTime start = null;
        LocalDateTime end = null;
        if (error == null) {
            try {
                start = LocalDateTime.parse(request.getParameter("startDate"));
                end = LocalDateTime.parse(request.getParameter("endDate"));
                if (start.isBefore(LocalDateTime.now().plusHours(1))) {
                    error = "Thời gian nhận xe cần cách hiện tại tối thiểu 1 giờ để chuẩn bị xe.";
                } else if (!end.isAfter(start.plusHours(4))) {
                    error = "Thời gian thuê tối thiểu là 4 giờ.";
                } else if (RentalStore.hasScheduleConflict(car.getId(), start, end)) {
                    error = "Khung giờ này đã có lịch đặt hoặc thời gian đệm (2 giờ) sạc pin/vệ sinh. Vui lòng chọn khung giờ khác.";
                }
            } catch (Exception e) {
                error = "Vui lòng chọn đầy đủ ngày giờ nhận xe và trả xe hợp lệ.";
            }
        }

        if (error != null) {
            request.setAttribute("bookingError", error);
            request.setAttribute("car", car);
            request.setAttribute("isLoggedIn", true);
            request.setAttribute("isSelfOwner", user.getId() == car.getOwnerId());
            request.setAttribute("phoneVerified", user.isPhoneVerified());
            request.setAttribute("samplePrice", RentalStore.calculatePrice(
                    car, LocalDateTime.now().plusHours(2), LocalDateTime.now().plusDays(1).plusHours(2), true, false, 0));
            request.getRequestDispatcher("/WEB-INF/views/public/car-detail.jsp").forward(request, response);
            return;
        }

        String paymentPlan = request.getParameter("paymentPlan");
        if (!"FULL".equals(paymentPlan) && !"DEPOSIT".equals(paymentPlan) && !"AT_PICKUP".equals(paymentPlan)) {
            paymentPlan = "DEPOSIT";
        }

        String deliveryMode = "HOME_DELIVERY".equals(request.getParameter("deliveryMode")) ? "HOME_DELIVERY" : "SELF_PICKUP";
        String deliveryAddress = request.getParameter("deliveryAddress") != null ? request.getParameter("deliveryAddress").trim() : "";
        boolean includeInsurance = "1".equals(request.getParameter("includeInsurance"));
        Integer kmParsed = parseIntOrNull(request.getParameter("kmEstimate"));
        int kmEstimate = (kmParsed != null) ? Math.max(0, kmParsed) : 8;

        // Chọn "Tới nơi mới thanh toán" (không cọc) -> Bỏ qua trang thanh toán online
        if ("AT_PICKUP".equals(paymentPlan)) {
            // ĐÃ SỬA: thêm 2 tham số cuối voucherCode=null, paymentChannel="CASH_AT_PICKUP"
            RentalOrder order = RentalStore.createOrder(
                    user, car, start, end, paymentPlan, "CASH_AT_PICKUP", null, 0L,
                    deliveryMode, deliveryAddress, includeInsurance, kmEstimate,
                    null, "CASH_AT_PICKUP");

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
                    "Khách " + user.getFullName() + " đặt " + car.getName() + " (Trả trực tiếp khi nhận xe).",
                    "/owner/dashboard"
            );
            response.sendRedirect(ctx + "/invoice?code=" + latestInv.getInvoiceCode() + "&created=1");
            return;
        }

        // Chọn Cọc 30% hoặc Trả đủ 100% -> Lưu nháp & sang trang Thanh toán (/rental/checkout)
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

    private void handleInvoiceView(HttpServletRequest request, HttpServletResponse response, String ctx)
            throws ServletException, IOException {
        String code = request.getParameter("code");
        RentalOrder foundOrder = null;
        Invoice foundInv = null;

        for (RentalOrder o : RentalStore.getAllOrders()) {
            for (Invoice inv : o.getInvoices()) {
                if (inv.getInvoiceCode().equals(code)) {
                    foundOrder = o;
                    foundInv = inv;
                    break;
                }
            }
            if (foundInv != null) break;
        }

        if (foundInv == null && !RentalStore.getAllOrders().isEmpty()) {
            foundOrder = RentalStore.getAllOrders().get(RentalStore.getAllOrders().size() - 1);
            if (!foundOrder.getInvoices().isEmpty()) {
                foundInv = foundOrder.getInvoices().get(foundOrder.getInvoices().size() - 1);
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