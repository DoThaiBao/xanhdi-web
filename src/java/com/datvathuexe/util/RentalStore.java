package com.datvathuexe.util;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

public class RentalStore {
    private static final AtomicInteger ORDER_SEQ = new AtomicInteger(100);
    private static final AtomicInteger INV_SEQ = new AtomicInteger(1000);
    private static final AtomicLong LAST_REFUND_CHECK_MS = new AtomicLong(0L);
    private static final long REFUND_CHECK_INTERVAL_MS = 10_000L;

    private static final double PLATFORM_FEE_RATE = 0.10;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter CODE_DATE_FMT = DateTimeFormatter.ofPattern("yyMMdd");

    public static class PriceBreakdown {
        public int days;
        public long baseAmount;
        public long discountAmount;
        public long insuranceAmount;
        public long deliveryFee;
        public long totalAmount;
        public long depositRequired;
        public long platformFee;
        public long ownerNetAmount;

        public int getDays() { return days; }
        public long getBaseAmount() { return baseAmount; }
        public long getDiscountAmount() { return discountAmount; }
        public long getInsuranceAmount() { return insuranceAmount; }
        public long getDeliveryFee() { return deliveryFee; }
        public long getTotalAmount() { return totalAmount; }
        public long getDepositRequired() { return depositRequired; }
        public long getPlatformFee() { return platformFee; }
        public long getOwnerNetAmount() { return ownerNetAmount; }
    }

    public static PriceBreakdown calculatePrice(Car car, LocalDateTime start, LocalDateTime end,
                                                boolean includeInsurance, boolean homeDelivery, int kmEstimate) {
        if (car == null) {
            throw new IllegalArgumentException("Thông tin xe không hợp lệ.");
        }
        if (start == null || end == null || !end.isAfter(start)) {
            throw new IllegalArgumentException("Thời gian nhận và trả xe không hợp lệ.");
        }

        PriceBreakdown pb = new PriceBreakdown();
        long minutes = Math.max(240, Duration.between(start, end).toMinutes());
        int days = (int) Math.ceil(minutes / 1440.0);
        if (days < 1) days = 1;

        pb.days = days;
        pb.baseAmount = Math.max(0L, car.getPricePerDay()) * days;

        if ("ELECTRIC".equalsIgnoreCase(car.getFuelType())) {
            long rawDiscount = Math.round(pb.baseAmount * 0.15);
            long cap = (days >= 3) ? 1_500_000L : 500_000L;
            pb.discountAmount = Math.min(rawDiscount, cap);
        } else {
            pb.discountAmount = 0L;
        }

        pb.insuranceAmount = includeInsurance ? (90_000L * days) : 0L;

        if (homeDelivery) {
            int extraKm = Math.max(0, kmEstimate - 5);
            pb.deliveryFee = extraKm * 15_000L;
        } else {
            pb.deliveryFee = 0L;
        }

        pb.totalAmount = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
        pb.depositRequired = Math.round(pb.totalAmount * 0.30);

        long serviceGross = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.deliveryFee);
        pb.platformFee = Math.round(serviceGross * PLATFORM_FEE_RATE);
        pb.ownerNetAmount = Math.max(0L, serviceGross - pb.platformFee);
        return pb;
    }

    /** Kiểm tra xung đột lịch trực tiếp bằng SQL (có khoảng đệm 2 giờ chuẩn bị xe). */
    public static boolean hasScheduleConflict(int carId, LocalDateTime newStart, LocalDateTime newEnd) {
        if (newStart == null || newEnd == null || !newEnd.isAfter(newStart)) {
            return true;
        }
        String sql = "SELECT COUNT(*) FROM rental_orders "
                + "WHERE car_id = ? AND status NOT IN ('REJECTED','CANCELLED') "
                + "AND start_time < ? AND end_time > ?";
        LocalDateTime bufferedStart = newStart.minusHours(2);
        LocalDateTime bufferedEnd = newEnd.plusHours(2);
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, carId);
            ps.setTimestamp(2, Timestamp.valueOf(bufferedEnd));
            ps.setTimestamp(3, Timestamp.valueOf(bufferedStart));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] hasScheduleConflict failed: " + e.getMessage());
        }
        return false;
    }

    // Overload 1 (12 tham số): dùng cho CheckoutServlet, PaymentGatewayServlet, ZaloPayPaymentServlet & CarRentalServlet
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime,
            String deliveryMode, String deliveryAddress, String paymentPlan,
            String idNumber, String licenseNo,
            String paymentChannel, String voucherCode, long voucherDiscount) {
        return createOrder(customer, car, startTime, endTime,
                deliveryMode, deliveryAddress, paymentPlan,
                idNumber, licenseNo, paymentChannel, voucherCode, voucherDiscount,
                true, 0);
    }

    // Overload 2 (12 tham số có includeInsurance & kmEstimate)
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime,
            String paymentPlan, String paymentChannel, String voucherCode, long voucherDiscount,
            String deliveryMode, String deliveryAddress,
            boolean includeInsurance, int kmEstimate) {
        String idNumber = (customer != null && customer.getIdNumber() != null && !customer.getIdNumber().trim().isEmpty())
                ? customer.getIdNumber().trim() : "Đã xác thực OTP";
        String licenseNo = (customer != null && customer.getLicenseNumber() != null && !customer.getLicenseNumber().trim().isEmpty())
                ? customer.getLicenseNumber().trim() : "GPLX-DEMO";
        return createOrder(customer, car, startTime, endTime,
                deliveryMode, deliveryAddress, paymentPlan,
                idNumber, licenseNo, paymentChannel, voucherCode, voucherDiscount,
                includeInsurance, kmEstimate);
    }

    // Hàm cốt lõi (14 tham số) - Thực thi trọn vẹn trong 1 transaction CSDL
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime,
            String deliveryMode, String deliveryAddress, String paymentPlan,
            String idNumber, String licenseNo,
            String paymentChannel, String voucherCode, long voucherDiscount,
            boolean includeInsurance, int kmEstimate) {

        if (customer == null || car == null) {
            throw new IllegalArgumentException("Thiếu thông tin khách hàng hoặc xe thuê.");
        }
        if (startTime == null || endTime == null || !endTime.isAfter(startTime)) {
            throw new IllegalArgumentException("Thời gian nhận và trả xe không hợp lệ.");
        }
        if (customer.getId() == car.getOwnerId()) {
            throw new IllegalStateException("Chủ xe không thể tự đặt thuê xe của chính mình.");
        }
        if (hasScheduleConflict(car.getId(), startTime, endTime)) {
            throw new IllegalStateException("Xe đã có lịch trùng trong khoảng thời gian này.");
        }

        String normDeliveryMode = "HOME_DELIVERY".equalsIgnoreCase(safeTrim(deliveryMode))
                ? "HOME_DELIVERY" : "SELF_PICKUP";
        String normPlan = normalizePlan(paymentPlan);
        String normChannel = safeTrim(paymentChannel).isEmpty() ? "BANK" : safeTrim(paymentChannel).toUpperCase();

        PriceBreakdown pb = calculatePrice(car, startTime, endTime, includeInsurance,
                "HOME_DELIVERY".equals(normDeliveryMode), kmEstimate);

        long grossBeforeVoucher = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
        long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
        long safeVoucher = Math.max(0L, Math.min(Math.max(0L, voucherDiscount), Math.min(maxPromo, grossBeforeVoucher)));
        long total = Math.max(0L, grossBeforeVoucher - safeVoucher);

        long deposit = "DEPOSIT".equals(normPlan) ? Math.round(total * 0.30)
                : ("FULL".equals(normPlan) ? total : 0L);

        long fee = pb.platformFee;
        long ownerNet = pb.ownerNetAmount;

        RentalOrder o = new RentalOrder();
        o.setOrderCode(generateOrderCode());
        o.setCarId(car.getId());
        o.setCarName(car.getName());
        o.setLicensePlate(car.getLicensePlate());
        o.setFuelType(car.getFuelType());
        o.setProvinceName(car.getProvinceName());

        o.setOwnerId(car.getOwnerId());
        o.setOwnerName(car.getOwnerName());
        o.setOwnerPhone(car.getOwnerPhone());

        o.setCustomerId(customer.getId());
        o.setCustomerName(customer.getFullName());
        o.setCustomerPhone(customer.getPhone());
        o.setCustomerIdNumber(!safeTrim(idNumber).isEmpty() ? safeTrim(idNumber) : customer.getIdNumber());
        o.setCustomerLicenseNo(!safeTrim(licenseNo).isEmpty() ? safeTrim(licenseNo) : customer.getLicenseNumber());

        o.setStartTime(startTime);
        o.setEndTime(endTime);
        o.setRentalDays(pb.days);
        o.setDeliveryMode(normDeliveryMode);
        String fallbackAddr = (car.getDistrictName() != null ? car.getDistrictName() + ", " : "") + car.getProvinceName();
        o.setDeliveryAddress("HOME_DELIVERY".equals(normDeliveryMode) && !safeTrim(deliveryAddress).isEmpty()
                ? safeTrim(deliveryAddress) : fallbackAddr);

        o.setPaymentPlan(normPlan);
        o.setBaseAmount(pb.baseAmount);
        o.setDiscountAmount(pb.discountAmount);
        o.setInsuranceAmount(pb.insuranceAmount);
        o.setDeliveryFee(pb.deliveryFee);
        o.setTotalAmount(total);
        o.setDepositRequired(deposit);
        o.setVoucherCode(safeVoucher > 0 && !safeTrim(voucherCode).isEmpty() ? safeTrim(voucherCode) : null);
        o.setVoucherDiscount(safeVoucher);
        o.setPlatformFee(fee);
        o.setOwnerNetAmount(ownerNet);

        boolean escrowed = false;
        long escrowAmt = 0L;
        if ("AT_PICKUP".equals(normPlan)) {
            o.setStatus("PENDING_OWNER");
            o.setPaidAmount(0L);
            o.setRemainingAmount(total);
            o.setPaymentChannel("CASH_AT_PICKUP");
        } else {
            o.setStatus("PENDING_OWNER");
            o.setPaidAmount(deposit);
            o.setRemainingAmount(Math.max(0L, total - deposit));
            o.setPaymentChannel(normChannel);

            escrowAmt = "FULL".equals(normPlan) ? ownerNet : Math.min(deposit, ownerNet);
            if (escrowAmt > 0) {
                WalletStore.addTripEscrow(o.getOwnerId(), escrowAmt, o.getOrderCode(),
                        "Tạm giữ tiền đơn #" + o.getOrderCode() + " (chờ hoàn tất chuyến & khóa 24h)");
                escrowed = true;
            }
        }

        try (Connection conn = DBConnection.getConnection()) {
            boolean prevAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                if (!insertOrderToDb(conn, o)) {
                    conn.rollback();
                    if (escrowed) {
                        WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
                    }
                    return null;
                }

                if ("AT_PICKUP".equals(normPlan)) {
                    addInvoice(conn, o, "BOOKING_SUMMARY", "PENDING", "ISSUED", 0L,
                            "Phiếu kê khai xác nhận đặt xe. Khách thanh toán 100% khi nhận xe.");
                } else {
                    String stage = "FULL".equals(normPlan) ? "FULL_PAYMENT_RECEIPT" : "DEPOSIT_RECEIPT";
                    String vNote = safeVoucher > 0
                            ? (" (Đã áp mã " + o.getVoucherCode() + " -" + String.format("%,d", safeVoucher) + "đ)")
                            : "";
                    addInvoice(conn, o, stage, normChannel, "PAID", deposit,
                            "Biên lai thanh toán trực tuyến thành công" + vNote + ".");
                }

                conn.commit();
            } catch (Exception txEx) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {}
                if (escrowed) {
                    WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
                }
                System.err.println("[RentalStore] createOrder transaction failed: " + txEx.getMessage());
                return null;
            } finally {
                try {
                    conn.setAutoCommit(prevAutoCommit);
                } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            if (escrowed) {
                WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
            }
            System.err.println("[RentalStore] createOrder connection failed: " + e.getMessage());
            return null;
        }

        return o;
    }

    public static synchronized boolean ownerApproveOrder(String orderCode) {
        if (safeTrim(orderCode).isEmpty()) return false;
        String sql = "UPDATE rental_orders SET status = 'CONFIRMED' WHERE order_code = ? AND status = 'PENDING_OWNER'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, orderCode.trim());
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            System.err.println("[RentalStore] ownerApproveOrder failed: " + e.getMessage());
            return false;
        }
    }

    public static synchronized boolean ownerRejectOrder(String orderCode) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || !"PENDING_OWNER".equals(o.getStatus())) return false;
        if ("REFUNDED".equals(o.getRefundStatus())) return false;

        boolean hasPaid = o.getPaidAmount() > 0;
        String sql = "UPDATE rental_orders SET status = 'REJECTED', "
                + "refund_status = ?, refund_destination = ?, refund_amount = ? "
                + "WHERE order_code = ? AND status = 'PENDING_OWNER' AND (refund_status IS NULL OR refund_status <> 'REFUNDED')";

        try (Connection conn = DBConnection.getConnection()) {
            boolean prevAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, hasPaid ? "REFUNDED" : o.getRefundStatus());
                    ps.setString(2, hasPaid ? "WALLET" : o.getRefundDestination());
                    ps.setLong(3, hasPaid ? o.getPaidAmount() : 0L);
                    ps.setString(4, o.getOrderCode());
                    if (ps.executeUpdate() != 1) {
                        conn.rollback();
                        return false;
                    }
                }

                if (hasPaid) {
                    o.setStatus("REJECTED");
                    o.setRefundStatus("REFUNDED");
                    o.setRefundDestination("WALLET");
                    o.setRefundAmount(o.getPaidAmount());
                    addInvoice(conn, o, "REFUND_RECEIPT", "WALLET", "REFUNDED", o.getPaidAmount(),
                            "Chủ xe từ chối lịch. Hoàn 100% về Ví XanhDi.");
                }
                conn.commit();
            } catch (Exception txEx) {
                try { conn.rollback(); } catch (SQLException ignored) {}
                System.err.println("[RentalStore] ownerRejectOrder failed: " + txEx.getMessage());
                return false;
            } finally {
                try { conn.setAutoCommit(prevAutoCommit); } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] ownerRejectOrder connection failed: " + e.getMessage());
            return false;
        }

        if (hasPaid) {
            WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
            WalletStore.refundToWallet(o.getCustomerId(), o.getPaidAmount(), o.getOrderCode(),
                    "Hoàn 100% tiền đơn #" + o.getOrderCode() + " do chủ xe từ chối");
        }
        return true;
    }

    public static synchronized boolean payRemainingOnPickup(String orderCode, String method) {
        RentalOrder o = findByCode(orderCode);
        if (o == null) return false;
        if (!"CONFIRMED".equals(o.getStatus()) && !"PENDING_OWNER".equals(o.getStatus())) return false;

        long due = Math.max(0L, o.getRemainingAmount());
        long newPaid = o.getPaidAmount() + due;
        String normMethod = safeTrim(method).isEmpty() ? "CASH_AT_PICKUP" : safeTrim(method);

        String sql = "UPDATE rental_orders SET status = 'IN_PROGRESS', paid_amount = ?, remaining_amount = 0 "
                + "WHERE order_code = ? AND status IN ('CONFIRMED', 'PENDING_OWNER')";

        try (Connection conn = DBConnection.getConnection()) {
            boolean prevAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setLong(1, newPaid);
                    ps.setString(2, o.getOrderCode());
                    if (ps.executeUpdate() != 1) {
                        conn.rollback();
                        return false;
                    }
                }

                o.setPaidAmount(newPaid);
                o.setRemainingAmount(0L);
                o.setStatus("IN_PROGRESS");

                if (due > 0) {
                    addInvoice(conn, o, "REMAINING_RECEIPT", normMethod, "PAID", due,
                            "Thanh toán nốt phần còn lại khi nhận xe.");
                }
                conn.commit();
                return true;
            } catch (Exception txEx) {
                try { conn.rollback(); } catch (SQLException ignored) {}
                System.err.println("[RentalStore] payRemainingOnPickup failed: " + txEx.getMessage());
                return false;
            } finally {
                try { conn.setAutoCommit(prevAutoCommit); } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] payRemainingOnPickup connection failed: " + e.getMessage());
            return false;
        }
    }

    public static synchronized boolean completeOrder(String orderCode) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || !"IN_PROGRESS".equals(o.getStatus())) return false;

        String sql = "UPDATE rental_orders SET status = 'COMPLETED', settled_to_owner = 1 "
                + "WHERE order_code = ? AND status = 'IN_PROGRESS' AND settled_to_owner = 0";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, o.getOrderCode());
            if (ps.executeUpdate() != 1) {
                return false;
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] completeOrder failed: " + e.getMessage());
            return false;
        }

        if ("FULL".equals(o.getPaymentPlan())) {
            WalletStore.schedule24hRelease(o.getOwnerId(), o.getOrderCode(), o.getOwnerNetAmount(),
                    "Tạm giữ an toàn 24h doanh thu đơn #" + o.getOrderCode() + " (đã trừ 10% phí sàn)");
        } else if ("DEPOSIT".equals(o.getPaymentPlan())) {
            long escrowed = Math.min(o.getDepositRequired(), o.getOwnerNetAmount());
            long releaseNet = escrowed - o.getPlatformFee();
            if (releaseNet > 0) {
                WalletStore.schedule24hRelease(o.getOwnerId(), o.getOrderCode(), releaseNet,
                        "Tạm giữ an toàn 24h phần cọc sau khi trừ 10% phí sàn đơn #" + o.getOrderCode());
            } else {
                WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
                if (releaseNet < 0) {
                    WalletStore.deductPlatformFee(o.getOwnerId(), Math.abs(releaseNet), o.getOrderCode(),
                            "Khấu trừ phần phí sàn 10% còn thiếu đơn #" + o.getOrderCode());
                }
            }
        } else {
            WalletStore.deductPlatformFee(o.getOwnerId(), o.getPlatformFee(), o.getOrderCode(),
                    "Phí sàn 10% cho đơn thu trực tiếp #" + o.getOrderCode());
        }
        return true;
    }

    public static synchronized boolean customerCancelBeforeApprove(String orderCode, int customerId,
                                                                   String refundDest, String reason) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || o.getCustomerId() != customerId || !"PENDING_OWNER".equals(o.getStatus())) return false;
        if ("REFUNDED".equals(o.getRefundStatus())) return false;

        String cleanReason = safeTrim(reason).isEmpty() ? "Khách thay đổi lịch trình" : safeTrim(reason);
        boolean hasPaid = o.getPaidAmount() > 0;
        String dest = "BANK".equalsIgnoreCase(refundDest) ? "BANK" : "WALLET";
        int delay = "BANK".equals(dest) ? 60 : 15;
        LocalDateTime eta = hasPaid ? LocalDateTime.now().plusSeconds(delay) : null;

        String sql = "UPDATE rental_orders SET status = 'CANCELLED', cancelled_by = 'CUSTOMER', cancel_reason = ?, "
                + "refund_status = ?, refund_destination = ?, refund_amount = ?, refund_eta = ? "
                + "WHERE order_code = ? AND customer_id = ? AND status = 'PENDING_OWNER' "
                + "AND (refund_status IS NULL OR refund_status <> 'REFUNDED')";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cleanReason);
            ps.setString(2, hasPaid ? "PROCESSING" : o.getRefundStatus());
            ps.setString(3, hasPaid ? dest : o.getRefundDestination());
            ps.setLong(4, hasPaid ? o.getPaidAmount() : 0L);
            ps.setTimestamp(5, eta != null ? Timestamp.valueOf(eta) : null);
            ps.setString(6, o.getOrderCode());
            ps.setInt(7, customerId);
            if (ps.executeUpdate() != 1) {
                return false;
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] customerCancelBeforeApprove failed: " + e.getMessage());
            return false;
        }

        WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());

        if (hasPaid) {
            o.setRefundDestination(dest);
            NotificationStore.push(
                    customerId,
                    "Đang hoàn tiền đơn #" + o.getOrderCode(),
                    "Đã hủy đơn thành công. Đang hoàn " + String.format("%,d", o.getPaidAmount())
                            + "đ về " + o.getRefundDestinationLabel() + " (dự kiến " + delay + " giây).",
                    "/customer/rentals"
            );
        }

        NotificationStore.push(
                o.getOwnerId(),
                "Khách đã hủy đơn #" + o.getOrderCode(),
                "Khách " + o.getCustomerName() + " đã hủy đơn thuê " + o.getCarName() + " trước khi bạn duyệt.",
                "/owner/dashboard"
        );
        return true;
    }

    public static synchronized boolean ownerCancelOrder(String orderCode, String reasonCode, String customNote) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || (!"PENDING_OWNER".equals(o.getStatus()) && !"CONFIRMED".equals(o.getStatus()))) return false;
        if ("REFUNDED".equals(o.getRefundStatus())) return false;

        String baseReason;
        if ("VEHICLE_ISSUE".equals(reasonCode)) baseReason = "Xe gặp sự cố kỹ thuật / bảo dưỡng đột xuất";
        else if ("SCHEDULE_CONFLICT".equals(reasonCode)) baseReason = "Trùng lịch vận hành đột xuất";
        else if ("CUSTOMER_REQUEST".equals(reasonCode)) baseReason = "Khách liên hệ nhờ hủy đơn";
        else baseReason = "Lý do vận hành từ chủ xe";

        String noteTrim = safeTrim(customNote);
        String fullReason = noteTrim.isEmpty() ? baseReason : (baseReason + " — " + noteTrim);
        boolean hasPaid = o.getPaidAmount() > 0;

        String sql = "UPDATE rental_orders SET status = 'CANCELLED', cancelled_by = 'OWNER', cancel_reason = ?, "
                + "refund_status = ?, refund_destination = ?, refund_amount = ? "
                + "WHERE order_code = ? AND status IN ('PENDING_OWNER', 'CONFIRMED') "
                + "AND (refund_status IS NULL OR refund_status <> 'REFUNDED')";

        try (Connection conn = DBConnection.getConnection()) {
            boolean prevAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, fullReason);
                    ps.setString(2, hasPaid ? "REFUNDED" : o.getRefundStatus());
                    ps.setString(3, hasPaid ? "WALLET" : o.getRefundDestination());
                    ps.setLong(4, hasPaid ? o.getPaidAmount() : 0L);
                    ps.setString(5, o.getOrderCode());
                    if (ps.executeUpdate() != 1) {
                        conn.rollback();
                        return false;
                    }
                }

                if (hasPaid) {
                    o.setStatus("CANCELLED");
                    o.setCancelledBy("OWNER");
                    o.setCancelReason(fullReason);
                    o.setRefundStatus("REFUNDED");
                    o.setRefundDestination("WALLET");
                    o.setRefundAmount(o.getPaidAmount());
                    addInvoice(conn, o, "REFUND_RECEIPT", "WALLET", "REFUNDED", o.getPaidAmount(),
                            "Chủ xe hủy đơn (" + fullReason + "). Hoàn 100% về Ví XanhDi.");
                }
                conn.commit();
            } catch (Exception txEx) {
                try { conn.rollback(); } catch (SQLException ignored) {}
                System.err.println("[RentalStore] ownerCancelOrder failed: " + txEx.getMessage());
                return false;
            } finally {
                try { conn.setAutoCommit(prevAutoCommit); } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] ownerCancelOrder connection failed: " + e.getMessage());
            return false;
        }

        WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());

        String refundText = "";
        if (hasPaid) {
            WalletStore.refundToWallet(o.getCustomerId(), o.getPaidAmount(), o.getOrderCode(),
                    "Hoàn 100% tiền đơn #" + o.getOrderCode() + " do chủ xe hủy (" + baseReason + ")");
            refundText = " Số tiền " + String.format("%,d", o.getPaidAmount()) + "đ đã hoàn 100% về Ví XanhDi.";
        }

        NotificationStore.push(
                o.getCustomerId(),
                "Đơn thuê #" + o.getOrderCode() + " đã bị chủ xe hủy",
                "Chủ xe " + o.getOwnerName() + " đã hủy đơn " + o.getCarName() + ". Lý do: " + fullReason + "." + refundText,
                "/customer/rentals"
        );
        return true;
    }

    public static synchronized void processPendingRefunds() {
        long now = System.currentTimeMillis();
        long last = LAST_REFUND_CHECK_MS.get();
        if (now - last < REFUND_CHECK_INTERVAL_MS || !LAST_REFUND_CHECK_MS.compareAndSet(last, now)) {
            return;
        }
        processPendingRefundsNow();
    }

    public static synchronized void processPendingRefundsNow() {
        String selectSql = "SELECT order_code FROM rental_orders "
                + "WHERE refund_status = 'PROCESSING' AND refund_eta IS NOT NULL AND refund_eta <= NOW()";
        List<String> dueCodes = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(selectSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                dueCodes.add(rs.getString("order_code"));
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] processPendingRefunds query failed: " + e.getMessage());
            return;
        }

        String claimSql = "UPDATE rental_orders SET refund_status = 'REFUNDED' "
                + "WHERE order_code = ? AND refund_status = 'PROCESSING'";

        for (String code : dueCodes) {
            RentalOrder o = findByCode(code);
            if (o == null || !"PROCESSING".equals(o.getRefundStatus())) continue;

            try (Connection conn = DBConnection.getConnection()) {
                boolean prevAutoCommit = conn.getAutoCommit();
                conn.setAutoCommit(false);
                try {
                    try (PreparedStatement cps = conn.prepareStatement(claimSql)) {
                        cps.setString(1, o.getOrderCode());
                        if (cps.executeUpdate() != 1) {
                            conn.rollback();
                            continue;
                        }
                    }

                    o.setRefundStatus("REFUNDED");
                    addInvoice(conn, o, "REFUND_RECEIPT", o.getRefundDestination(), "REFUNDED", o.getRefundAmount(),
                            "Hoàn 100% tiền hủy đơn về " + o.getRefundDestinationLabel() + ".");
                    conn.commit();
                } catch (Exception txEx) {
                    try { conn.rollback(); } catch (SQLException ignored) {}
                    System.err.println("[RentalStore] processPendingRefunds tx failed for " + code + ": " + txEx.getMessage());
                    continue;
                } finally {
                    try { conn.setAutoCommit(prevAutoCommit); } catch (SQLException ignored) {}
                }
            } catch (SQLException e) {
                System.err.println("[RentalStore] processPendingRefunds conn failed: " + e.getMessage());
                continue;
            }

            if ("WALLET".equals(o.getRefundDestination()) && o.getRefundAmount() > 0) {
                WalletStore.refundToWallet(o.getCustomerId(), o.getRefundAmount(), o.getOrderCode(),
                        "Hoàn 100% tiền hủy đơn #" + o.getOrderCode());
            }

            NotificationStore.push(
                    o.getCustomerId(),
                    "Hoàn tiền thành công đơn #" + o.getOrderCode(),
                    "Đã hoàn +" + String.format("%,d", o.getRefundAmount()) + "đ về " + o.getRefundDestinationLabel() + ".",
                    "/wallet"
            );
        }
    }

    private static void addInvoice(Connection conn, RentalOrder o, String stage, String method, String status,
                                   long paidThisTime, String note) throws SQLException {
        Invoice inv = new Invoice();
        inv.setInvoiceCode(generateInvoiceCode());
        inv.setOrderCode(o.getOrderCode());
        inv.setPaymentStage(stage);
        inv.setPaymentMethod(method);
        inv.setStatus(status);
        inv.setCustomerName(o.getCustomerName());
        inv.setCustomerPhone(o.getCustomerPhone());
        inv.setOwnerName(o.getOwnerName());
        inv.setOwnerPhone(o.getOwnerPhone());
        inv.setCarName(o.getCarName());
        inv.setLicensePlate(o.getLicensePlate());
        inv.setScheduleText(o.getStartTimeFormatted() + " → " + o.getEndTimeFormatted() + " (" + o.getRentalDays() + " ngày)");
        inv.setBaseAmount(o.getBaseAmount());
        inv.setDiscountAmount(o.getDiscountAmount());
        inv.setVoucherCode(o.getVoucherCode());
        inv.setVoucherDiscount(o.getVoucherDiscount());
        inv.setInsuranceAmount(o.getInsuranceAmount());
        inv.setDeliveryFee(o.getDeliveryFee());
        inv.setTotalOrderAmount(o.getTotalAmount());
        inv.setPaidThisTime(paidThisTime);
        inv.setTotalPaidSoFar(o.getPaidAmount());
        inv.setRemainingAmount(o.getRemainingAmount());
        inv.setPlatformFee(o.getPlatformFee());
        inv.setOwnerNetAmount(o.getOwnerNetAmount());
        inv.setNote(note);

        String sql = "INSERT INTO invoices (invoice_code, order_code, invoice_type, payment_method, amount, voucher_code, voucher_discount, platform_fee, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, inv.getInvoiceCode());
            ps.setString(2, o.getOrderCode());
            ps.setString(3, stage);
            ps.setString(4, method);
            ps.setLong(5, paidThisTime);
            ps.setString(6, o.getVoucherCode());
            ps.setLong(7, o.getVoucherDiscount());
            ps.setLong(8, o.getPlatformFee());
            ps.setString(9, status);
            ps.executeUpdate();
        }
        o.getInvoices().add(inv);
    }

    private static boolean insertOrderToDb(Connection conn, RentalOrder o) throws SQLException {
        String sql = "INSERT INTO rental_orders ("
                + "order_code, car_id, car_name, license_plate, fuel_type, province_name, "
                + "owner_id, owner_name, owner_phone, customer_id, customer_name, customer_phone, "
                + "customer_id_number, customer_license_no, start_time, end_time, rental_days, "
                + "delivery_mode, delivery_address, payment_plan, status, base_amount, discount_amount, "
                + "insurance_amount, delivery_fee, total_amount, deposit_required, paid_amount, "
                + "remaining_amount, owner_net_amount, voucher_code, voucher_discount, platform_fee, "
                + "payment_channel, settled_to_owner"
                + ") VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, o.getOrderCode());
            ps.setInt(2, o.getCarId());
            ps.setString(3, o.getCarName());
            ps.setString(4, o.getLicensePlate());
            ps.setString(5, o.getFuelType());
            ps.setString(6, o.getProvinceName());
            ps.setInt(7, o.getOwnerId());
            ps.setString(8, o.getOwnerName());
            ps.setString(9, o.getOwnerPhone());
            ps.setInt(10, o.getCustomerId());
            ps.setString(11, o.getCustomerName());
            ps.setString(12, o.getCustomerPhone());
            ps.setString(13, o.getCustomerIdNumber());
            ps.setString(14, o.getCustomerLicenseNo());
            ps.setTimestamp(15, Timestamp.valueOf(o.getStartTime()));
            ps.setTimestamp(16, Timestamp.valueOf(o.getEndTime()));
            ps.setInt(17, o.getRentalDays());
            ps.setString(18, o.getDeliveryMode());
            ps.setString(19, o.getDeliveryAddress());
            ps.setString(20, o.getPaymentPlan());
            ps.setString(21, o.getStatus());
            ps.setLong(22, o.getBaseAmount());
            ps.setLong(23, o.getDiscountAmount());
            ps.setLong(24, o.getInsuranceAmount());
            ps.setLong(25, o.getDeliveryFee());
            ps.setLong(26, o.getTotalAmount());
            ps.setLong(27, o.getDepositRequired());
            ps.setLong(28, o.getPaidAmount());
            ps.setLong(29, o.getRemainingAmount());
            ps.setLong(30, o.getOwnerNetAmount());
            ps.setString(31, o.getVoucherCode());
            ps.setLong(32, o.getVoucherDiscount());
            ps.setLong(33, o.getPlatformFee());
            ps.setString(34, o.getPaymentChannel());
            ps.setInt(35, o.isSettledToOwner() ? 1 : 0);
            return ps.executeUpdate() > 0;
        }
    }

    private static RentalOrder mapOrderRow(ResultSet rs) throws SQLException {
        RentalOrder o = new RentalOrder();
        o.setOrderCode(rs.getString("order_code"));
        o.setCarId(rs.getInt("car_id"));
        o.setCarName(rs.getString("car_name"));
        o.setLicensePlate(rs.getString("license_plate"));
        o.setFuelType(rs.getString("fuel_type"));
        o.setProvinceName(rs.getString("province_name"));
        o.setOwnerId(rs.getInt("owner_id"));
        o.setOwnerName(rs.getString("owner_name"));
        o.setOwnerPhone(rs.getString("owner_phone"));
        o.setCustomerId(rs.getInt("customer_id"));
        o.setCustomerName(rs.getString("customer_name"));
        o.setCustomerPhone(rs.getString("customer_phone"));
        o.setCustomerIdNumber(rs.getString("customer_id_number"));
        o.setCustomerLicenseNo(rs.getString("customer_license_no"));
        if (rs.getTimestamp("start_time") != null) o.setStartTime(rs.getTimestamp("start_time").toLocalDateTime());
        if (rs.getTimestamp("end_time") != null) o.setEndTime(rs.getTimestamp("end_time").toLocalDateTime());
        o.setRentalDays(rs.getInt("rental_days"));
        o.setDeliveryMode(rs.getString("delivery_mode"));
        o.setDeliveryAddress(rs.getString("delivery_address"));
        o.setPaymentPlan(rs.getString("payment_plan"));
        o.setStatus(rs.getString("status"));
        o.setBaseAmount(rs.getLong("base_amount"));
        o.setDiscountAmount(rs.getLong("discount_amount"));
        o.setInsuranceAmount(rs.getLong("insurance_amount"));
        o.setDeliveryFee(rs.getLong("delivery_fee"));
        o.setTotalAmount(rs.getLong("total_amount"));
        o.setDepositRequired(rs.getLong("deposit_required"));
        o.setPaidAmount(rs.getLong("paid_amount"));
        o.setRemainingAmount(rs.getLong("remaining_amount"));
        o.setOwnerNetAmount(rs.getLong("owner_net_amount"));
        o.setVoucherCode(rs.getString("voucher_code"));
        o.setVoucherDiscount(rs.getLong("voucher_discount"));
        o.setPlatformFee(rs.getLong("platform_fee"));
        o.setPaymentChannel(rs.getString("payment_channel"));
        o.setSettledToOwner(rs.getInt("settled_to_owner") == 1);
        o.setCancelledBy(rs.getString("cancelled_by"));
        o.setCancelReason(rs.getString("cancel_reason"));
        o.setRefundStatus(rs.getString("refund_status"));
        o.setRefundDestination(rs.getString("refund_destination"));
        o.setRefundAmount(rs.getLong("refund_amount"));
        if (rs.getTimestamp("refund_eta") != null) o.setRefundEta(rs.getTimestamp("refund_eta").toLocalDateTime());
        if (rs.getTimestamp("created_at") != null) {
            o.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime().format(FMT));
        }
        o.setInvoices(new ArrayList<>());
        return o;
    }

    /** Nạp danh sách đơn hàng và toàn bộ hóa đơn liên quan chỉ trong 2 truy vấn (chống N+1). */
    private static List<RentalOrder> mapOrdersBatch(Connection conn, ResultSet rs) throws SQLException {
        Map<String, RentalOrder> orderMap = new LinkedHashMap<>();
        while (rs.next()) {
            RentalOrder o = mapOrderRow(rs);
            orderMap.put(o.getOrderCode(), o);
        }
        if (orderMap.isEmpty()) {
            return Collections.emptyList();
        }

        String placeholders = String.join(",", Collections.nCopies(orderMap.size(), "?"));
        String invSql = "SELECT * FROM invoices WHERE order_code IN (" + placeholders + ") ORDER BY issued_at ASC";
        try (PreparedStatement ips = conn.prepareStatement(invSql)) {
            int idx = 1;
            for (String orderCode : orderMap.keySet()) {
                ips.setString(idx++, orderCode);
            }
            try (ResultSet irs = ips.executeQuery()) {
                while (irs.next()) {
                    String oc = irs.getString("order_code");
                    RentalOrder o = orderMap.get(oc);
                    if (o == null) continue;

                    Invoice inv = new Invoice();
                    inv.setInvoiceCode(irs.getString("invoice_code"));
                    inv.setOrderCode(o.getOrderCode());
                    inv.setPaymentStage(irs.getString("invoice_type"));
                    inv.setPaymentMethod(irs.getString("payment_method"));
                    inv.setStatus(irs.getString("status"));
                    if (irs.getTimestamp("issued_at") != null) {
                        inv.setIssuedAt(irs.getTimestamp("issued_at").toLocalDateTime().format(FMT));
                    }
                    inv.setCustomerName(o.getCustomerName());
                    inv.setCustomerPhone(o.getCustomerPhone());
                    inv.setOwnerName(o.getOwnerName());
                    inv.setOwnerPhone(o.getOwnerPhone());
                    inv.setCarName(o.getCarName());
                    inv.setLicensePlate(o.getLicensePlate());
                    inv.setScheduleText(o.getStartTimeFormatted() + " → " + o.getEndTimeFormatted() + " (" + o.getRentalDays() + " ngày)");
                    inv.setBaseAmount(o.getBaseAmount());
                    inv.setDiscountAmount(o.getDiscountAmount());
                    inv.setVoucherCode(irs.getString("voucher_code"));
                    inv.setVoucherDiscount(irs.getLong("voucher_discount"));
                    inv.setInsuranceAmount(o.getInsuranceAmount());
                    inv.setDeliveryFee(o.getDeliveryFee());
                    inv.setTotalOrderAmount(o.getTotalAmount());
                    inv.setPaidThisTime(irs.getLong("amount"));
                    inv.setTotalPaidSoFar(o.getPaidAmount());
                    inv.setRemainingAmount(o.getRemainingAmount());
                    inv.setPlatformFee(irs.getLong("platform_fee"));
                    inv.setOwnerNetAmount(o.getOwnerNetAmount());
                    o.getInvoices().add(inv);
                }
            }
        }
        return new ArrayList<>(orderMap.values());
    }

    public static RentalOrder findByCode(String code) {
        if (safeTrim(code).isEmpty()) return null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE order_code = ?")) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                List<RentalOrder> list = mapOrdersBatch(conn, rs);
                return list.isEmpty() ? null : list.get(0);
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByCode failed: " + e.getMessage());
        }
        return null;
    }

    /** Tìm trực tiếp đơn hàng chứa mã hóa đơn cụ thể mà không cần load toàn bộ bảng. */
    public static RentalOrder findByInvoiceCode(String invoiceCode) {
        if (safeTrim(invoiceCode).isEmpty()) return null;
        String sql = "SELECT r.* FROM rental_orders r "
                + "INNER JOIN invoices i ON r.order_code = i.order_code "
                + "WHERE i.invoice_code = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, invoiceCode.trim());
            try (ResultSet rs = ps.executeQuery()) {
                List<RentalOrder> list = mapOrdersBatch(conn, rs);
                return list.isEmpty() ? null : list.get(0);
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByInvoiceCode failed: " + e.getMessage());
        }
        return null;
    }

    public static List<RentalOrder> findByCustomerId(int customerId) {
        processPendingRefunds();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE customer_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                return mapOrdersBatch(conn, rs);
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByCustomerId failed: " + e.getMessage());
        }
        return Collections.emptyList();
    }

    public static List<RentalOrder> findByOwnerId(int ownerId) {
        processPendingRefunds();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE owner_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                return mapOrdersBatch(conn, rs);
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByOwnerId failed: " + e.getMessage());
        }
        return Collections.emptyList();
    }

    public static List<RentalOrder> getAllOrders() {
        processPendingRefunds();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders ORDER BY created_at DESC");
             ResultSet rs = ps.executeQuery()) {
            return mapOrdersBatch(conn, rs);
        } catch (SQLException e) {
            System.err.println("[RentalStore] getAllOrders failed: " + e.getMessage());
        }
        return Collections.emptyList();
    }

    private static String normalizePlan(String plan) {
        String p = safeTrim(plan).toUpperCase();
        if ("FULL".equals(p) || "DEPOSIT".equals(p) || "AT_PICKUP".equals(p)) {
            return p;
        }
        return "DEPOSIT";
    }

    private static String generateOrderCode() {
        String datePart = LocalDate.now().format(CODE_DATE_FMT);
        int randPart = ThreadLocalRandom.current().nextInt(100, 1000);
        int seqPart = Math.floorMod(ORDER_SEQ.getAndIncrement(), 900) + 100;
        return "XD-R" + datePart + "-" + randPart + seqPart;
    }

    private static String generateInvoiceCode() {
        String datePart = LocalDate.now().format(CODE_DATE_FMT);
        int randPart = ThreadLocalRandom.current().nextInt(100, 1000);
        int seqPart = Math.floorMod(INV_SEQ.getAndIncrement(), 9000) + 1000;
        return "XD-INV-" + datePart + "-" + randPart + seqPart;
    }

    private static String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }
}