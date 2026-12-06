package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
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
import java.util.Map;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/rental/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        @SuppressWarnings("unchecked")
        Map<String, Object> draft = (Map<String, Object>) session.getAttribute("PENDING_CHECKOUT");
        if (draft == null) {
            response.sendRedirect(request.getContextPath() + "/cars");
            return;
        }

        Car car = CarStore.findById((Integer) draft.get("carId"));
        LocalDateTime start = (LocalDateTime) draft.get("start");
        LocalDateTime end = (LocalDateTime) draft.get("end");
        boolean includeInsurance = (Boolean) draft.get("includeInsurance");
        boolean homeDelivery = "HOME_DELIVERY".equals(draft.get("deliveryMode"));
        int kmEstimate = (Integer) draft.get("kmEstimate");

        RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(car, start, end, includeInsurance, homeDelivery, kmEstimate);

        request.setAttribute("car", car);
        request.setAttribute("draft", draft);
        request.setAttribute("pb", pb);
        request.setAttribute("walletBalance", WalletStore.getAvailableBalance(user.getId()));
        request.setAttribute("vouchers", VoucherStore.getAll());
        request.getRequestDispatcher("/WEB-INF/views/public/checkout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(ctx + "/login");
            return;
        }

        @SuppressWarnings("unchecked")
        Map<String, Object> draft = (Map<String, Object>) session.getAttribute("PENDING_CHECKOUT");
        if (draft == null) {
            response.sendRedirect(ctx + "/customer/rentals");
            return;
        }

        String channel = "BANK".equals(request.getParameter("paymentChannel")) ? "BANK" : "WALLET";
        String voucherCode = request.getParameter("voucherCode") == null ? "" : request.getParameter("voucherCode").trim().toUpperCase();

        Car car = CarStore.findById((Integer) draft.get("carId"));
        LocalDateTime start = (LocalDateTime) draft.get("start");
        LocalDateTime end = (LocalDateTime) draft.get("end");
        String paymentPlan = (String) draft.get("paymentPlan");
        String deliveryMode = (String) draft.get("deliveryMode");
        String deliveryAddress = (String) draft.get("deliveryAddress");
        boolean includeInsurance = (Boolean) draft.get("includeInsurance");
        int kmEstimate = (Integer) draft.get("kmEstimate");

        // Kiểm tra trùng lịch lại lần cuối trước khi trừ tiền
        if (RentalStore.hasScheduleConflict(car.getId(), start, end)) {
            request.setAttribute("checkoutError", "Rất tiếc, khung giờ này vừa có người khác đặt trước. Vui lòng chọn giờ khác.");
            doGet(request, response);
            return;
        }

        RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(
                car, start, end, includeInsurance, "HOME_DELIVERY".equals(deliveryMode), kmEstimate);

        VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                voucherCode, channel, pb.baseAmount, pb.discountAmount, pb.totalAmount);
        if (!vr.valid) {
            request.setAttribute("checkoutError", vr.message);
            doGet(request, response);
            return;
        }

        long finalTotal = Math.max(0L, pb.totalAmount - vr.discountAmount);
        long payNow = "FULL".equals(paymentPlan) ? finalTotal : Math.round(finalTotal * 0.30);

        // Nếu thanh toán bằng Ví XanhDi -> Kiểm tra và trừ số dư nguyên tử
        if ("WALLET".equals(channel)) {
            boolean paidOk = WalletStore.payFromWallet(user.getId(), payNow, "NEW_ORDER",
                    "Thanh toán " + ("FULL".equals(paymentPlan) ? "100%" : "cọc 30%") + " thuê " + car.getName());
            if (!paidOk) {
                request.setAttribute("checkoutError", "Số dư Ví XanhDi không đủ ("
                        + String.format("%,d", WalletStore.getAvailableBalance(user.getId()))
                        + "đ). Vui lòng nạp thêm hoặc chọn Ngân hàng / VietQR.");
                doGet(request, response);
                return;
            }
        }

        // Xóa draft trước khi tạo đơn để chống bấm đúp thanh toán 2 lần
        session.removeAttribute("PENDING_CHECKOUT");

        // ĐÃ SỬA: thêm 2 tham số cuối voucherCode và channel
        RentalOrder order = RentalStore.createOrder(
                user, car, start, end, paymentPlan, channel,
                vr.discountAmount > 0 ? voucherCode : null, vr.discountAmount,
                deliveryMode, deliveryAddress, includeInsurance, kmEstimate,
                vr.discountAmount > 0 ? voucherCode : null, channel);

        Invoice latestInv = order.getInvoices().get(order.getInvoices().size() - 1);

        NotificationStore.push(
                user.getId(),
                "Thanh toán & Đặt xe thành công #" + order.getOrderCode(),
                "Đã thanh toán " + String.format("%,d", payNow) + "đ qua "
                        + ("WALLET".equals(channel) ? "Ví XanhDi" : "Ngân hàng/VietQR")
                        + ". Mã hóa đơn: " + latestInv.getInvoiceCode(),
                "/invoice?code=" + latestInv.getInvoiceCode()
        );

        NotificationStore.push(
                car.getOwnerId(),
                "Đơn thuê đã thanh toán #" + order.getOrderCode(),
                "Khách " + user.getFullName() + " vừa đặt " + car.getName()
                        + " (" + order.getPaymentPlanLabel() + "). Tiền thực nhận: "
                        + String.format("%,d", order.getOwnerNetAmount()) + "đ.",
                "/owner/dashboard"
        );

        response.sendRedirect(ctx + "/invoice?code=" + latestInv.getInvoiceCode() + "&created=1");
    }
}