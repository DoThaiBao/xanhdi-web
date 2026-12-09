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
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

public class RentalStore {
    private static final AtomicInteger ORDER_SEQ = new AtomicInteger(100);
    private static final AtomicInteger INV_SEQ = new AtomicInteger(1000);
    private static final double PLATFORM_FEE_RATE = 0.10;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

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
        PriceBreakdown pb = new PriceBreakdown();
        long minutes = Math.max(240, Duration.between(start, end).toMinutes());
        int days = (int) Math.ceil(minutes / 1440.0);
        if (days < 1) days = 1;

        pb.days = days;
        pb.baseAmount = car.getPricePerDay() * days;

        if ("ELECTRIC".equals(car.getFuelType())) {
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

    /** Kiểm tra conflict bằng SQL trực tiếp — không load toàn bộ đơn. */
    public static boolean hasScheduleConflict(int carId, LocalDateTime newStart, LocalDateTime newEnd) {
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

    // Overload 1 (12 tham số): dùng cho CheckoutServlet & MoMoPaymentServlet
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime, String deliveryMode, String deliveryAddress, String paymentPlan, String idNumber, String licenseNo, String paymentChannel, String voucherCode, long voucherDiscount) {
        return createOrder(customer, car, startTime, endTime,
                deliveryMode, deliveryAddress, paymentPlan,
                idNumber, licenseNo, paymentChannel, voucherCode, voucherDiscount,
                true, 0);
    }

    // Overload 2 (12 tham số có includeInsurance & kmEstimate): dùng cho CarRentalServlet
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime,
            String paymentPlan, String paymentChannel, String voucherCode, long voucherDiscount,
            String deliveryMode, String deliveryAddress,
            boolean includeInsurance, int kmEstimate) {
        String idNumber = (customer.getIdNumber() != null && !customer.getIdNumber().trim().isEmpty())
                ? customer.getIdNumber().trim() : "Đã xác thực OTP";
        String licenseNo = (customer.getLicenseNumber() != null && !customer.getLicenseNumber().trim().isEmpty())
                ? customer.getLicenseNumber().trim() : "GPLX-DEMO";
        return createOrder(customer, car, startTime, endTime,
                deliveryMode, deliveryAddress, paymentPlan,
                idNumber, licenseNo, paymentChannel, voucherCode, voucherDiscount,
                includeInsurance, kmEstimate);
    }

    // Hàm cốt lõi (14 tham số)
    public static synchronized RentalOrder createOrder(
            User customer, Car car, LocalDateTime startTime, LocalDateTime endTime,
            String deliveryMode, String deliveryAddress, String paymentPlan,
            String idNumber, String licenseNo,
            String paymentChannel, String voucherCode, long voucherDiscount,
            boolean includeInsurance, int kmEstimate) {

        if (hasScheduleConflict(car.getId(), startTime, endTime)) {
            throw new IllegalStateException("Xe đã có lịch trùng trong khoảng thời gian này.");
        }

        PriceBreakdown pb = calculatePrice(car, startTime, endTime, includeInsurance,
                "HOME_DELIVERY".equals(deliveryMode), kmEstimate);

        long grossBeforeVoucher = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
        long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
        long safeVoucher = Math.max(0L, Math.min(voucherDiscount, Math.min(maxPromo, grossBeforeVoucher)));
        long total = Math.max(0L, grossBeforeVoucher - safeVoucher);

        long deposit = "DEPOSIT".equals(paymentPlan) ? Math.round(total * 0.30)
                : ("FULL".equals(paymentPlan) ? total : 0L);

        long fee = pb.platformFee;
        long ownerNet = pb.ownerNetAmount;

        RentalOrder o = new RentalOrder();
        o.setOrderCode("XD-R" + (System.currentTimeMillis() % 100000) + ORDER_SEQ.getAndIncrement());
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
        o.setCustomerIdNumber(idNumber != null && !idNumber.isEmpty() ? idNumber : customer.getIdNumber());
        o.setCustomerLicenseNo(licenseNo != null && !licenseNo.isEmpty() ? licenseNo : customer.getLicenseNumber());

        o.setStartTime(startTime);
        o.setEndTime(endTime);
        o.setRentalDays(pb.days);
        o.setDeliveryMode(deliveryMode);
        o.setDeliveryAddress("HOME_DELIVERY".equals(deliveryMode) && deliveryAddress != null && !deliveryAddress.isEmpty()
                ? deliveryAddress : (car.getDistrictName() + ", " + car.getProvinceName()));

        o.setPaymentPlan(paymentPlan);
        o.setBaseAmount(pb.baseAmount);
        o.setDiscountAmount(pb.discountAmount);
        o.setInsuranceAmount(pb.insuranceAmount);
        o.setDeliveryFee(pb.deliveryFee);
        o.setTotalAmount(total);
        o.setDepositRequired(deposit);
        o.setVoucherCode(safeVoucher > 0 ? voucherCode : null);
        o.setVoucherDiscount(safeVoucher);
        o.setPlatformFee(fee);
        o.setOwnerNetAmount(ownerNet);

        boolean escrowed = false;
        if ("AT_PICKUP".equals(paymentPlan)) {
            o.setStatus("PENDING_OWNER");
            o.setPaidAmount(0L);
            o.setRemainingAmount(total);
            o.setPaymentChannel("CASH_AT_PICKUP");
        } else {
            o.setStatus("PENDING_OWNER");
            o.setPaidAmount(deposit);
            o.setRemainingAmount(Math.max(0L, total - deposit));
            o.setPaymentChannel(paymentChannel);

            long escrowAmt = "FULL".equals(paymentPlan) ? ownerNet : Math.min(deposit, ownerNet);
            WalletStore.addTripEscrow(o.getOwnerId(), escrowAmt, o.getOrderCode(),
                    "Tạm giữ tiền đơn #" + o.getOrderCode() + " (chờ hoàn tất chuyến & khóa 24h)");
            escrowed = true;
        }

        if (!insertOrderToDb(o)) {
            if (escrowed) {
                WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
            }
            return null;
        }

        if ("AT_PICKUP".equals(paymentPlan)) {
            addInvoice(o, "BOOKING_SUMMARY", "PENDING", "ISSUED", 0L,
                    "Phiếu kê khai xác nhận đặt xe. Khách thanh toán 100% khi nhận xe.");
        } else {
            String stage = "FULL".equals(paymentPlan) ? "FULL_PAYMENT_RECEIPT" : "DEPOSIT_RECEIPT";
            String vNote = safeVoucher > 0 ? (" (Đã áp mã " + voucherCode + " -" + String.format("%,d", safeVoucher) + "đ)") : "";
            addInvoice(o, stage, paymentChannel, "PAID", deposit,
                    "Biên lai thanh toán trực tuyến thành công" + vNote + ".");
        }

        return o;
    }

    public static synchronized boolean ownerApproveOrder(String orderCode) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || !"PENDING_OWNER".equals(o.getStatus())) return false;
        o.setStatus("CONFIRMED");
        updateOrderInDb(o);
        return true;
    }

    public static synchronized boolean ownerRejectOrder(String orderCode) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || !"PENDING_OWNER".equals(o.getStatus())) return false;
        if ("REFUNDED".equals(o.getRefundStatus())) return false;

        o.setStatus("REJECTED");

        if (o.getPaidAmount() > 0) {
            WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());
            WalletStore.refundToWallet(o.getCustomerId(), o.getPaidAmount(), o.getOrderCode(),
                    "Hoàn 100% tiền đơn #" + o.getOrderCode() + " do chủ xe từ chối");
            o.setRefundStatus("REFUNDED");
            o.setRefundDestination("WALLET");
            o.setRefundAmount(o.getPaidAmount());
            addInvoice(o, "REFUND_RECEIPT", "WALLET", "REFUNDED", o.getPaidAmount(),
                    "Chủ xe từ chối lịch. Hoàn 100% về Ví XanhDi.");
        }
        updateOrderInDb(o);
        return true;
    }

    public static synchronized boolean payRemainingOnPickup(String orderCode, String method) {
        RentalOrder o = findByCode(orderCode);
        if (o == null) return false;
        if (!"CONFIRMED".equals(o.getStatus()) && !"PENDING_OWNER".equals(o.getStatus())) return false;

        long due = o.getRemainingAmount();
        if (due > 0) {
            o.setPaidAmount(o.getPaidAmount() + due);
            o.setRemainingAmount(0L);
            addInvoice(o, "REMAINING_RECEIPT", method, "PAID", due,
                    "Thanh toán nốt phần còn lại khi nhận xe.");
        }
        o.setStatus("IN_PROGRESS");
        updateOrderInDb(o);
        return true;
    }

    public static synchronized boolean completeOrder(String orderCode) {
        RentalOrder o = findByCode(orderCode);
        if (o == null) return false;
        if (!"IN_PROGRESS".equals(o.getStatus())) return false;

        o.setStatus("COMPLETED");

        if (!o.isSettledToOwner()) {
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
            o.setSettledToOwner(true);
        }
        updateOrderInDb(o);
        return true;
    }

    public static synchronized boolean customerCancelBeforeApprove(String orderCode, int customerId,
                                                                   String refundDest, String reason) {
        RentalOrder o = findByCode(orderCode);
        if (o == null || o.getCustomerId() != customerId || !"PENDING_OWNER".equals(o.getStatus())) return false;
        if ("REFUNDED".equals(o.getRefundStatus())) return false;

        o.setStatus("CANCELLED");
        o.setCancelledBy("CUSTOMER");
        o.setCancelReason((reason == null || reason.trim().isEmpty()) ? "Khách thay đổi lịch trình" : reason.trim());
        WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());

        if (o.getPaidAmount() > 0) {
            String dest = "BANK".equalsIgnoreCase(refundDest) ? "BANK" : "WALLET";
            int delay = "BANK".equals(dest) ? 60 : 15;
            o.setRefundDestination(dest);
            o.setRefundAmount(o.getPaidAmount());
            o.setRefundStatus("PROCESSING");
            o.setRefundEta(LocalDateTime.now().plusSeconds(delay));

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
        updateOrderInDb(o);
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

        String noteTrim = customNote == null ? "" : customNote.trim();
        String fullReason = noteTrim.isEmpty() ? baseReason : (baseReason + " — " + noteTrim);

        o.setStatus("CANCELLED");
        o.setCancelledBy("OWNER");
        o.setCancelReason(fullReason);
        WalletStore.cancelOrderEscrow(o.getOwnerId(), o.getOrderCode());

        String refundText = "";
        if (o.getPaidAmount() > 0) {
            WalletStore.refundToWallet(o.getCustomerId(), o.getPaidAmount(), o.getOrderCode(),
                    "Hoàn 100% tiền đơn #" + o.getOrderCode() + " do chủ xe hủy (" + baseReason + ")");
            o.setRefundStatus("REFUNDED");
            o.setRefundDestination("WALLET");
            o.setRefundAmount(o.getPaidAmount());
            addInvoice(o, "REFUND_RECEIPT", "WALLET", "REFUNDED", o.getPaidAmount(),
                    "Chủ xe hủy đơn (" + fullReason + "). Hoàn 100% về Ví XanhDi.");
            refundText = " Số tiền " + String.format("%,d", o.getPaidAmount()) + "đ đã hoàn 100% về Ví XanhDi.";
        }

        NotificationStore.push(
                o.getCustomerId(),
                "Đơn thuê #" + o.getOrderCode() + " đã bị chủ xe hủy",
                "Chủ xe " + o.getOwnerName() + " đã hủy đơn " + o.getCarName() + ". Lý do: " + fullReason + "." + refundText,
                "/customer/rentals"
        );
        updateOrderInDb(o);
        return true;
    }

    public static synchronized void processPendingRefunds() {
        String sql = "SELECT order_code FROM rental_orders WHERE refund_status = 'PROCESSING' AND refund_eta IS NOT NULL AND refund_eta <= NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<String> dueCodes = new ArrayList<>();
            while (rs.next()) dueCodes.add(rs.getString("order_code"));

            for (String code : dueCodes) {
                RentalOrder o = findByCode(code);
                if (o != null && "PROCESSING".equals(o.getRefundStatus())) {
                    o.setRefundStatus("REFUNDED");
                    if ("WALLET".equals(o.getRefundDestination()) && o.getRefundAmount() > 0) {
                        WalletStore.refundToWallet(o.getCustomerId(), o.getRefundAmount(), o.getOrderCode(),
                                "Hoàn 100% tiền hủy đơn #" + o.getOrderCode());
                    }
                    addInvoice(o, "REFUND_RECEIPT", o.getRefundDestination(), "REFUNDED", o.getRefundAmount(),
                            "Hoàn 100% tiền hủy đơn về " + o.getRefundDestinationLabel() + ".");
                    updateOrderInDb(o);
                    NotificationStore.push(
                            o.getCustomerId(),
                            "Hoàn tiền thành công đơn #" + o.getOrderCode(),
                            "Đã hoàn +" + String.format("%,d", o.getRefundAmount()) + "đ về " + o.getRefundDestinationLabel() + ".",
                            "/wallet"
                    );
                }
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] processPendingRefunds failed: " + e.getMessage());
        }
    }

    private static void addInvoice(RentalOrder o, String stage, String method, String status,
                                   long paidThisTime, String note) {
        Invoice inv = new Invoice();
        inv.setInvoiceCode("XD-INV-" + (System.currentTimeMillis() % 100000) + INV_SEQ.getAndIncrement());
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

        String sql = "INSERT INTO invoices (invoice_code, order_code, invoice_type, payment_method, amount, voucher_code, voucher_discount, platform_fee, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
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
        } catch (SQLException e) {
            System.err.println("[RentalStore] addInvoice failed: " + e.getMessage());
        }
        o.getInvoices().add(inv);
    }

    private static boolean insertOrderToDb(RentalOrder o) {
        String sql = "INSERT INTO rental_orders (order_code, car_id, car_name, license_plate, fuel_type, province_name, owner_id, owner_name, owner_phone, customer_id, customer_name, customer_phone, customer_id_number, customer_license_no, start_time, end_time, rental_days, delivery_mode, delivery_address, payment_plan, status, base_amount, discount_amount, insurance_amount, delivery_fee, total_amount, deposit_required, paid_amount, remaining_amount, owner_net_amount, voucher_code, voucher_discount, platform_fee, payment_channel, settled_to_owner) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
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
        } catch (SQLException e) {
            System.err.println("[RentalStore] insertOrderToDb failed: " + e.getMessage());
            return false;
        }
    }

    private static void updateOrderInDb(RentalOrder o) {
        String sql = "UPDATE rental_orders SET status=?, paid_amount=?, remaining_amount=?, settled_to_owner=?, cancelled_by=?, cancel_reason=?, refund_status=?, refund_destination=?, refund_amount=?, refund_eta=? WHERE order_code=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, o.getStatus());
            ps.setLong(2, o.getPaidAmount());
            ps.setLong(3, o.getRemainingAmount());
            ps.setInt(4, o.isSettledToOwner() ? 1 : 0);
            ps.setString(5, o.getCancelledBy());
            ps.setString(6, o.getCancelReason());
            ps.setString(7, o.getRefundStatus());
            ps.setString(8, o.getRefundDestination());
            ps.setLong(9, o.getRefundAmount());
            ps.setTimestamp(10, o.getRefundEta() != null ? Timestamp.valueOf(o.getRefundEta()) : null);
            ps.setString(11, o.getOrderCode());
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[RentalStore] updateOrderInDb failed: " + e.getMessage());
        }
    }

    private static RentalOrder mapOrder(Connection conn, ResultSet rs) throws SQLException {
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

        List<Invoice> invs = new ArrayList<>();
        try (PreparedStatement ips = conn.prepareStatement("SELECT * FROM invoices WHERE order_code = ? ORDER BY issued_at ASC")) {
            ips.setString(1, o.getOrderCode());
            try (ResultSet irs = ips.executeQuery()) {
                while (irs.next()) {
                    Invoice inv = new Invoice();
                    inv.setInvoiceCode(irs.getString("invoice_code"));
                    inv.setOrderCode(o.getOrderCode());
                    inv.setPaymentStage(irs.getString("invoice_type"));
                    inv.setPaymentMethod(irs.getString("payment_method"));
                    inv.setStatus(irs.getString("status"));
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
                    invs.add(inv);
                }
            }
        }
        o.setInvoices(invs);
        return o;
    }

    public static RentalOrder findByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE order_code = ?")) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapOrder(conn, rs);
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByCode failed: " + e.getMessage());
        }
        return null;
    }

    public static List<RentalOrder> findByCustomerId(int customerId) {
        processPendingRefunds();
        List<RentalOrder> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE customer_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapOrder(conn, rs));
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByCustomerId failed: " + e.getMessage());
        }
        return list;
    }

    public static List<RentalOrder> findByOwnerId(int ownerId) {
        processPendingRefunds();
        List<RentalOrder> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders WHERE owner_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapOrder(conn, rs));
            }
        } catch (SQLException e) {
            System.err.println("[RentalStore] findByOwnerId failed: " + e.getMessage());
        }
        return list;
    }

    public static List<RentalOrder> getAllOrders() {
        processPendingRefunds();
        List<RentalOrder> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM rental_orders ORDER BY created_at DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapOrder(conn, rs));
        } catch (SQLException e) {
            System.err.println("[RentalStore] getAllOrders failed: " + e.getMessage());
        }
        return list;
    }
}