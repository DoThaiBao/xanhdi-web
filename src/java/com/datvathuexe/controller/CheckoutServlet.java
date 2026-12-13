package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.model.Voucher;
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
import java.util.Collections;
import java.util.List;
import java.util.Map;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/rental/checkout"})
public class CheckoutServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(ctx + "/login");
            return;
        }

        @SuppressWarnings("unchecked")
        Map<String, Object> draft = (Map<String, Object>) session.getAttribute("PENDING_CHECKOUT");
        if (draft == null || draft.get("carId") == null) {
            response.sendRedirect(ctx + "/cars");
            return;
        }

        Car car = CarStore.findById((Integer) draft.get("carId"));
        if (car == null) {
            session.removeAttribute("PENDING_CHECKOUT");
            response.sendRedirect(ctx + "/cars");
            return;
        }

        LocalDateTime start = (LocalDateTime) draft.get("start");
        LocalDateTime end = (LocalDateTime) draft.get("end");
        if (start == null || end == null) {
            response.sendRedirect(ctx + "/car/detail?id=" + car.getId());
            return;
        }

        boolean includeInsurance = Boolean.TRUE.equals(draft.get("includeInsurance"));
        boolean homeDelivery = "HOME_DELIVERY".equals(draft.get("deliveryMode"));
        int kmEstimate = (draft.get("kmEstimate") instanceof Number)
                ? ((Number) draft.get("kmEstimate")).intValue() : 0;

        RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(
                car, start, end, includeInsurance, homeDelivery, kmEstimate);

        request.setAttribute("car", car);
        request.setAttribute("draft", draft);
        request.setAttribute("pb", pb);

        request.setAttribute("pbDays", pb.days);
        request.setAttribute("pbBaseAmount", pb.baseAmount);
        request.setAttribute("pbDiscountAmount", pb.discountAmount);
        request.setAttribute("pbInsuranceAmount", pb.insuranceAmount);
        request.setAttribute("pbDeliveryFee", pb.deliveryFee);
        request.setAttribute("pbTotalAmount", pb.totalAmount);
        // SỬA: PriceBreakdown không có field platformFee — dùng ownerNetAmount hoặc bỏ dòng này
        request.setAttribute("pbOwnerNetAmount", pb.ownerNetAmount);

        request.setAttribute("walletBalance", WalletStore.getAvailableBalance(user.getId()));

        List<Voucher> vouchers = VoucherStore.getAll();
        request.setAttribute("vouchers", vouchers != null ? vouchers : Collections.emptyList());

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
        if (draft == null || draft.get("carId") == null) {
            response.sendRedirect(ctx + "/customer/rentals");
            return;
        }

        Car car = CarStore.findById((Integer) draft.get("carId"));
        if (car == null) {
            session.removeAttribute("PENDING_CHECKOUT");
            response.sendRedirect(ctx + "/cars");
            return;
        }

        String channel = "BANK".equals(request.getParameter("paymentChannel")) ? "BANK" : "WALLET";
        String voucherCode = request.getParameter("voucherCode") == null
                ? "" : request.getParameter("voucherCode").trim().toUpperCase();

        LocalDateTime start = (LocalDateTime) draft.get("start");
        LocalDateTime end = (LocalDateTime) draft.get("end");
        if (start == null || end == null) {
            session.removeAttribute("PENDING_CHECKOUT");
            response.sendRedirect(ctx + "/car/detail?id=" + car.getId());
            return;
        }

        String paymentPlan = normalizePaymentPlan((String) draft.get("paymentPlan"));
        String deliveryMode = (String) draft.get("deliveryMode");
        if (deliveryMode == null) deliveryMode = "SELF_PICKUP";
        String deliveryAddress = draft.get("deliveryAddress") != null
                ? String.valueOf(draft.get("deliveryAddress")) : "";
        boolean includeInsurance = Boolean.TRUE.equals(draft.get("includeInsurance"));
        int kmEstimate = (draft.get("kmEstimate") instanceof Number)
                ? ((Number) draft.get("kmEstimate")).intValue() : 0;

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

        long grossBeforeVoucher = Math.max(0L,
                pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
        long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
        long safeVoucher = Math.max(0L, Math.min(vr.discountAmount, Math.min(maxPromo, grossBeforeVoucher)));
        long finalTotal = Math.max(0L, grossBeforeVoucher - safeVoucher);
        long payNow = "FULL".equals(paymentPlan) ? finalTotal : Math.round(finalTotal * 0.30);

        // Trừ tiền ví (nếu chọn WALLET) — chỉ trừ khi payNow > 0
        boolean walletPaid = false;
        if ("WALLET".equals(channel) && payNow > 0) {
            walletPaid = WalletStore.payFromWallet(user.getId(), payNow, "NEW_ORDER",
                    "Thanh toán " + ("FULL".equals(paymentPlan) ? "100%" : "cọc 30%") + " thuê " + car.getName());
            if (!walletPaid) {
                request.setAttribute("checkoutError", "Số dư Ví XanhDi không đủ ("
                        + String.format("%,d", WalletStore.getAvailableBalance(user.getId()))
                        + "đ). Vui lòng nạp thêm hoặc chọn Ngân hàng / Mã QR Demo.");
                doGet(request, response);
                return;
            }
        }

        // Xóa draft trước khi tạo đơn để chống bấm đúp thanh toán 2 lần
        session.removeAttribute("PENDING_CHECKOUT");

        RentalOrder order = null;
        try {
            String idNumber = (user.getIdNumber() != null && !user.getIdNumber().trim().isEmpty())
                    ? user.getIdNumber().trim() : "Đã xác thực";
            String licenseNo = (user.getLicenseNumber() != null && !user.getLicenseNumber().trim().isEmpty())
                    ? user.getLicenseNumber().trim() : "Đã xác thực";
            order = RentalStore.createOrder(
                    user, car, start, end,
                    deliveryMode, deliveryAddress, paymentPlan,
                    idNumber, licenseNo,
                    channel, safeVoucher > 0 ? voucherCode : null, safeVoucher);
        } catch (Exception e) {
            System.err.println("[CheckoutServlet] createOrder failed: " + e.getMessage());
        }

        if (order == null) {
            if (walletPaid) {
                WalletStore.refundToWallet(user.getId(), payNow, "ROLLBACK_CHECKOUT",
                        "Hoàn tiền do tạo đơn thất bại");
            }
            request.setAttribute("checkoutError", "Không thể tạo đơn thuê. Vui lòng thử lại sau ít phút.");
            session.setAttribute("PENDING_CHECKOUT", draft);
            doGet(request, response);
            return;
        }

        Invoice latestInv = (order.getInvoices() != null && !order.getInvoices().isEmpty())
                ? order.getInvoices().get(order.getInvoices().size() - 1)
                : null;
        String invoiceUrl = (latestInv != null)
                ? ("/invoice?code=" + latestInv.getInvoiceCode())
                : "/customer/rentals";

        NotificationStore.push(
                user.getId(),
                "Thanh toán & Đặt xe thành công #" + order.getOrderCode(),
                "Đã thanh toán " + String.format("%,d", payNow) + "đ qua "
                        + ("WALLET".equals(channel) ? "Ví XanhDi" : "Ngân hàng / Mã QR Demo")
                        + (latestInv != null ? ". Mã hóa đơn: " + latestInv.getInvoiceCode() : ""),
                invoiceUrl
        );

        NotificationStore.push(
                car.getOwnerId(),
                "Đơn thuê đã thanh toán #" + order.getOrderCode(),
                "Khách " + user.getFullName() + " vừa đặt " + car.getName()
                        + " (" + order.getPaymentPlanLabel() + "). Tiền thực nhận: "
                        + String.format("%,d", order.getOwnerNetAmount()) + "đ.",
                "/owner/dashboard"
        );

        response.sendRedirect(ctx + invoiceUrl + (latestInv != null ? "&created=1" : ""));
    }

    private String normalizePaymentPlan(String paymentPlan) {
        if ("FULL".equals(paymentPlan) || "DEPOSIT".equals(paymentPlan) || "AT_PICKUP".equals(paymentPlan)) {
            return paymentPlan;
        }
        return "DEPOSIT";
    }
}