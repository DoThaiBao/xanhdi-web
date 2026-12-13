package com.datvathuexe.util;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

public class RideStore {
    private static final AtomicInteger RIDE_SEQ = new AtomicInteger(200);
    private static final double PLATFORM_FEE_RATE = 0.10;

    public static class FareBreakdown {
        public long baseFare;
        public long evDiscount;
        public long subtotalBeforeVoucher;
        public long platformFee;
        public long driverNetAmount;

        public long getBaseFare() { return baseFare; }
        public long getEvDiscount() { return evDiscount; }
        public long getSubtotalBeforeVoucher() { return subtotalBeforeVoucher; }
        public long getPlatformFee() { return platformFee; }
        public long getDriverNetAmount() { return driverNetAmount; }
    }

    public static class FeasibilityResult {
        public boolean feasible;
        public String reason;
        public LocalDateTime estimatedEnd;
        public LocalDateTime bufferEnd;
        public LocalDateTime nextAvailableAt;
        public int travelMinutes;
        public int bufferMinutes;

        public boolean isFeasible() { return feasible; }
        public String getReason() { return reason; }
        public int getTravelMinutes() { return travelMinutes; }
        public int getBufferMinutes() { return bufferMinutes; }

        public String getEstimatedEndFormatted() {
            return estimatedEnd == null ? "" : estimatedEnd.format(DateTimeFormatter.ofPattern("HH:mm dd/MM"));
        }

        public String getBufferEndFormatted() {
            return bufferEnd == null ? "" : bufferEnd.format(DateTimeFormatter.ofPattern("HH:mm dd/MM"));
        }

        public String getNextAvailableFormatted() {
            return nextAvailableAt == null ? "" : nextAvailableAt.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
        }
    }

    /** Kiểm tra kép: chỉ coi là đã thanh toán online khi paidOnline=true VÀ KHÔNG phải CASH */
    private static boolean isActuallyPaidOnline(RideBooking r) {
        if (r == null) return false;
        String pm = r.getPaymentMethod();
        return r.isPaidOnline() && pm != null && !"CASH".equalsIgnoreCase(pm.trim());
    }

    public static FeasibilityResult estimateTiming(DriverProfile driver, String tripType,
                                                   int distanceKm, LocalDateTime start) {
        int km = Math.max(2, distanceKm);
        double avgSpeedKmH = ("AIRPORT".equals(tripType) || km >= 40) ? 50.0 : 35.0;
        int oneWayMins = Math.max(20, (int) Math.ceil((km / avgSpeedKmH) * 60.0));

        int travelMins = "ROUND_TRIP".equals(tripType) ? (oneWayMins * 2) + 60 : oneWayMins;
        int bufferMins = "AIRPORT".equals(tripType) ? 45 : (km >= 60 ? 60 : 30);
        if (driver != null && driver.isElectric() && km >= 120) {
            bufferMins += 30;
        }

        FeasibilityResult res = new FeasibilityResult();
        res.travelMinutes = travelMins;
        res.bufferMinutes = bufferMins;
        res.estimatedEnd = start.plusMinutes(travelMins);
        res.bufferEnd = res.estimatedEnd.plusMinutes(bufferMins);
        res.feasible = true;
        return res;
    }

    public static FeasibilityResult checkFeasibility(int driverId, String tripType,
                                                     int distanceKm, LocalDateTime newStart) {
        DriverProfile driver = DriverStore.findById(driverId);
        FeasibilityResult res = estimateTiming(driver, tripType, distanceKm, newStart);

        if (driver == null) {
            res.feasible = false;
            res.reason = "Không tìm thấy thông tin tài xế.";
            return res;
        }
        if (driver.isSuspended()) {
            res.feasible = false;
            res.reason = "Tài xế đang tạm khóa nhận chuyến do độ chuyên cần dưới 60%.";
            return res;
        }

        LocalDateTime newEndWithBuffer = res.bufferEnd;
        LocalDateTime earliestFree = null;

        for (RideBooking existing : getBusySlotsForDriver(driverId)) {
            LocalDateTime exStart = existing.getPickupTime();
            LocalDateTime exBufferEnd = existing.getBufferEndTime() != null
                    ? existing.getBufferEndTime()
                    : exStart.plusMinutes(90);

            if (newStart.isBefore(exBufferEnd) && newEndWithBuffer.isAfter(exStart)) {
                res.feasible = false;
                if (earliestFree == null || exBufferEnd.isAfter(earliestFree)) {
                    earliestFree = exBufferEnd;
                }
                res.reason = "Không khả thi: Tài xế đã có lịch " + existing.getTripTypeLabel().toLowerCase()
                        + " (" + existing.getSlotRangeText() + ", đã gồm thời gian di chuyển & quay đầu). "
                        + "Rảnh sớm nhất từ " + earliestFree.format(DateTimeFormatter.ofPattern("HH:mm dd/MM")) + ".";
            }
        }

        if (!res.feasible) {
            res.nextAvailableAt = earliestFree;
        } else {
            res.reason = "Khả thi • Dự kiến trả khách lúc " + res.getEstimatedEndFormatted()
                    + " (chạy ~" + res.travelMinutes + "p, đệm quay đầu " + res.bufferMinutes + "p).";
        }
        return res;
    }

    public static FareBreakdown calculateFare(String tripType, String vehicleClass, int distanceKm) {
        int km = Math.max(2, distanceKm);
        long openFee = 25_000L;
        long perKm = 17_000L;
        boolean isEV = false;
        long evCap = 0L;

        if ("EV_4".equals(vehicleClass) || "EV_5".equals(vehicleClass)) {
            openFee = 20_000L;
            perKm = 13_000L;
            isEV = true;
            evCap = 300_000L;
        } else if ("EV_7".equals(vehicleClass)) {
            openFee = 25_000L;
            perKm = 16_000L;
            isEV = true;
            evCap = 400_000L;
        }

        long raw = openFee + (long) km * perKm;
        if ("ROUND_TRIP".equals(tripType)) raw = Math.round(raw * 1.85);
        else if ("AIRPORT".equals(tripType)) raw += 30_000L;

        FareBreakdown fb = new FareBreakdown();
        fb.baseFare = raw;
        fb.evDiscount = isEV ? Math.min(Math.round(raw * 0.15), evCap) : 0L;
        fb.subtotalBeforeVoucher = Math.max(0L, fb.baseFare - fb.evDiscount);
        fb.platformFee = Math.round(fb.subtotalBeforeVoucher * PLATFORM_FEE_RATE);
        fb.driverNetAmount = Math.max(0L, fb.subtotalBeforeVoucher - fb.platformFee);
        return fb;
    }

    public static synchronized RideBooking createDirectRide(User customer, DriverProfile driver,
                                                            String tripType, String pickupAddress,
                                                            String dropoffAddress, int distanceKm,
                                                            LocalDateTime pickupTime, String paymentMethod,
                                                            String voucherCode, long voucherDiscount, String note) {
        String normalizedPm = (paymentMethod == null) ? "CASH" : paymentMethod.trim().toUpperCase();
        if (!"WALLET".equals(normalizedPm) && !"BANK".equals(normalizedPm)) {
            normalizedPm = "CASH";
        }
        boolean paidOnline = "WALLET".equals(normalizedPm) || "BANK".equals(normalizedPm);

        FareBreakdown fb = calculateFare(tripType, driver.getVehicleClass(), distanceKm);
        FeasibilityResult timing = estimateTiming(driver, tripType, distanceKm, pickupTime);
        long finalFare = Math.max(0L, fb.subtotalBeforeVoucher - voucherDiscount);

        RideBooking r = new RideBooking();
        r.setRideCode("XD-C" + (System.currentTimeMillis() % 100000) + RIDE_SEQ.getAndIncrement());
        r.setCustomerId(customer.getId());
        r.setCustomerName(customer.getFullName());
        r.setCustomerPhone(customer.getPhone());

        r.setDriverId(driver.getId());
        r.setDriverShortName(driver.getShortName());
        r.setDriverName(driver.getFullName());
        r.setDriverPhone(driver.getPhone());
        r.setDriverVehicleName(driver.getVehicleName());
        r.setDriverLicensePlate(driver.getLicensePlate());
        r.setDriverMaskedPlate(driver.getMaskedPlate());

        r.setTripType(tripType);
        r.setVehicleClass(driver.getVehicleClass());
        r.setProvinceName(driver.getProvinceName());
        r.setPickupAddress(pickupAddress);
        r.setDropoffAddress(dropoffAddress);
        r.setDistanceKm(Math.max(2, distanceKm));
        r.setPickupTime(pickupTime);
        r.setEstimatedEndTime(timing.estimatedEnd);
        r.setBufferEndTime(timing.bufferEnd);
        r.setNote(note);

        r.setPaymentMethod(normalizedPm);
        r.setPaidOnline(paidOnline);
        r.setVoucherCode(voucherDiscount > 0 ? voucherCode : null);
        r.setVoucherDiscount(voucherDiscount);

        r.setBaseFare(fb.baseFare);
        r.setEvDiscount(fb.evDiscount);
        r.setTotalFare(finalFare);
        r.setPlatformFee(fb.platformFee);
        r.setDriverNetAmount(fb.driverNetAmount);
        r.setStatus("PENDING_DRIVER");

        if (!insertRideToDb(r)) {
            return null;
        }

        if (isActuallyPaidOnline(r)) {
            WalletStore.addTripEscrow(driver.getId(), r.getDriverNetAmount(), r.getRideCode(),
                    "Tạm giữ thu nhập chuyến #" + r.getRideCode() + " (chờ tài xế xác nhận)");
        }

        NotificationStore.push(
                customer.getId(),
                "Đã gửi yêu cầu tới " + driver.getShortName() + " (#" + r.getRideCode() + ")",
                "Tuyến " + pickupAddress + " → " + dropoffAddress + " (" + String.format("%,d", finalFare)
                        + "đ). Thông tin chi tiết & SĐT tài xế sẽ mở ngay sau khi tài xế xác nhận.",
                "/customer/rides"
        );

        NotificationStore.push(
                driver.getId(),
                "Khách đặt đích danh xe của bạn #" + r.getRideCode(),
                "Tuyến " + pickupAddress + " → " + dropoffAddress + " (" + r.getDistanceKm()
                        + "km, đón " + r.getPickupTimeFormatted() + "). Thực nhận: "
                        + String.format("%,d", r.getDriverNetAmount()) + "đ.",
                "/driver/waiting-rides"
        );

        return r;
    }

    public static synchronized boolean driverAcceptRide(String rideCode, int driverId) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getDriverId() != driverId || !"PENDING_DRIVER".equals(r.getStatus())) return false;

        r.setStatus("ACCEPTED");
        updateRideInDb(r);
        NotificationStore.push(
                r.getCustomerId(),
                "Tài xế đã xác nhận chuyến #" + r.getRideCode(),
                "Tài xế " + r.getDriverName() + " (SĐT: " + r.getDriverPhone() + ", biển số "
                        + r.getDriverLicensePlate() + ") đã xác nhận đón bạn lúc " + r.getPickupTimeFormatted() + ".",
                "/customer/rides"
        );
        return true;
    }

    public static synchronized boolean driverRejectRide(String rideCode, int driverId) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getDriverId() != driverId || !"PENDING_DRIVER".equals(r.getStatus())) return false;

        r.setStatus("REJECTED");
        r.setCancelledBy("DRIVER");
        r.setCancelReason("Tài xế từ chối nhận lịch");
        DriverStore.adjustDiligence(driverId, -3);
        WalletStore.cancelOrderEscrow(driverId, r.getRideCode());

        String refundMsg = "";
        if (isActuallyPaidOnline(r) && r.getTotalFare() > 0) {
            WalletStore.refundToWallet(r.getCustomerId(), r.getTotalFare(), r.getRideCode(),
                    "Hoàn 100% tiền chuyến #" + r.getRideCode() + " do tài xế từ chối");
            r.setRefundStatus("REFUNDED");
            r.setRefundDestination("WALLET");
            r.setRefundAmount(r.getTotalFare());
            r.setRefundEta(null);
            refundMsg = " Tiền đã hoàn 100% về Ví XanhDi để bạn chọn tài xế khác.";
        } else {
            r.setRefundStatus("NONE");
            r.setRefundDestination("WALLET");
            r.setRefundAmount(0L);
            r.setRefundEta(null);
        }

        updateRideInDb(r);
        NotificationStore.push(
                r.getCustomerId(),
                "Tài xế đã từ chối chuyến #" + r.getRideCode(),
                r.getDriverShortName() + " chưa thể nhận lịch này." + refundMsg,
                "/ride/book"
        );
        return true;
    }

    public static synchronized boolean driverStartTrip(String rideCode, int driverId) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getDriverId() != driverId || !"ACCEPTED".equals(r.getStatus())) return false;

        r.setStatus("IN_PROGRESS");
        updateRideInDb(r);
        NotificationStore.push(
                r.getCustomerId(),
                "Chuyến #" + r.getRideCode() + " đã khởi hành",
                "Tài xế " + r.getDriverName() + " đã đón bạn. Chúc bạn thượng lộ bình an!",
                "/customer/rides"
        );
        return true;
    }

    public static synchronized boolean driverCompleteTrip(String rideCode, int driverId) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getDriverId() != driverId || !"IN_PROGRESS".equals(r.getStatus())) return false;

        r.setStatus("COMPLETED");
        DriverStore.recordCompletedTrip(driverId);

        if (!r.isSettledToDriver()) {
            if (isActuallyPaidOnline(r)) {
                WalletStore.schedule24hRelease(driverId, r.getRideCode(), r.getDriverNetAmount(),
                        "Tạm giữ an toàn 24h thu nhập chuyến #" + r.getRideCode() + " (đã trừ 10% phí sàn)");
            } else {
                WalletStore.deductPlatformFee(driverId, r.getPlatformFee(), r.getRideCode(),
                        "Phí sàn 10% chuyến tiền mặt #" + r.getRideCode());
            }
            r.setSettledToDriver(true);
        }

        updateRideInDb(r);
        NotificationStore.push(
                r.getCustomerId(),
                "Hoàn thành chuyến #" + r.getRideCode() + " — Hãy chấm sao tài xế",
                "Chuyến đi cùng tài xế " + r.getDriverName() + " đã hoàn tất. Bạn hãy vào chấm sao chất lượng nhé!",
                "/customer/rides"
        );
        return true;
    }

    /**
     * Khách hàng CHỈ được hủy khi tài xế chưa nhận (PENDING_DRIVER).
     * - Đã thanh toán online (WALLET / ZaloPay BANK đã chốt): hoàn 100% về Ví XanhDi.
     * - Tiền mặt (CASH): chỉ đổi trạng thái CANCELLED, tuyệt đối KHÔNG hoàn ví.
     */
    public static synchronized boolean customerCancelBeforeAccept(String rideCode, int customerId,
                                                                  String refundDest, String reason) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getCustomerId() != customerId || !"PENDING_DRIVER".equals(r.getStatus())) {
            return false;
        }

        r.setStatus("CANCELLED");
        r.setCancelledBy("CUSTOMER");
        r.setCancelReason((reason == null || reason.trim().isEmpty()) ? "Khách thay đổi lịch trình" : reason.trim());
        WalletStore.cancelOrderEscrow(r.getDriverId(), r.getRideCode());

        if (isActuallyPaidOnline(r) && r.getTotalFare() > 0) {
            WalletStore.refundToWallet(r.getCustomerId(), r.getTotalFare(), r.getRideCode(),
                    "Hoàn 100% tiền hủy chuyến #" + r.getRideCode());
            r.setRefundDestination("WALLET");
            r.setRefundAmount(r.getTotalFare());
            r.setRefundStatus("REFUNDED");
            r.setRefundEta(null);

            NotificationStore.push(
                    customerId,
                    "Đã hủy chuyến & hoàn tiền #" + r.getRideCode(),
                    "Đã hủy chuyến thành công. Hoàn 100% (" + String.format("%,d", r.getTotalFare())
                            + "đ) trực tiếp về Ví XanhDi của bạn.",
                    "/wallet"
            );
        } else {
            r.setRefundDestination("WALLET");
            r.setRefundAmount(0L);
            r.setRefundStatus("NONE");
            r.setRefundEta(null);

            NotificationStore.push(
                    customerId,
                    "Đã hủy chuyến tiền mặt #" + r.getRideCode(),
                    "Chuyến #" + r.getRideCode() + " đã hủy thành công. Vì thanh toán tiền mặt khi đi xe nên không phát sinh hoàn tiền vào ví.",
                    "/customer/rides"
            );
        }

        updateRideInDb(r);
        NotificationStore.push(
                r.getDriverId(),
                "Khách đã hủy yêu cầu #" + r.getRideCode(),
                "Khách đã hủy chuyến trước khi bạn xác nhận. Lịch của bạn đã được mở lại tự động.",
                "/driver/waiting-rides"
        );
        return true;
    }

    /**
     * Sau khi tài xế đã nhận (ACCEPTED), CHỈ tài xế mới có quyền hủy chuyến.
     * - Nếu khách đã thanh toán online -> hoàn 100% về Ví XanhDi.
     * - Nếu tiền mặt (CASH) -> không hoàn ví.
     */
    public static synchronized boolean driverCancelRide(String rideCode, int driverId,
                                                        String reasonCode, String customNote) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getDriverId() != driverId || !"ACCEPTED".equals(r.getStatus())) return false;

        String baseReason;
        boolean driverFault = false;
        if ("NO_SHOW".equals(reasonCode)) baseReason = "Không thấy khách ra điểm đón quá giờ hẹn";
        else if ("CUSTOMER_CANCELLED".equals(reasonCode)) baseReason = "Khách gọi báo không cần đi nữa";
        else if ("WRONG_PICKUP".equals(reasonCode)) baseReason = "Sai điểm đón / không liên lạc được với khách";
        else if ("VEHICLE_ISSUE".equals(reasonCode)) { baseReason = "Xe gặp sự cố đột xuất trên đường đón"; driverFault = true; }
        else { baseReason = "Lý do cá nhân từ tài xế"; driverFault = true; }

        if (driverFault) DriverStore.adjustDiligence(driverId, -5);

        String noteTrim = customNote == null ? "" : customNote.trim();
        String fullReason = noteTrim.isEmpty() ? baseReason : (baseReason + " — " + noteTrim);

        r.setStatus("CANCELLED");
        r.setCancelledBy("DRIVER");
        r.setCancelReason(fullReason);
        WalletStore.cancelOrderEscrow(driverId, r.getRideCode());

        String refundText = "";
        if (isActuallyPaidOnline(r) && r.getTotalFare() > 0) {
            WalletStore.refundToWallet(r.getCustomerId(), r.getTotalFare(), r.getRideCode(),
                    "Hoàn 100% tiền chuyến #" + r.getRideCode() + " do tài xế hủy (" + baseReason + ")");
            r.setRefundStatus("REFUNDED");
            r.setRefundDestination("WALLET");
            r.setRefundAmount(r.getTotalFare());
            r.setRefundEta(null);
            refundText = " Số tiền " + String.format("%,d", r.getTotalFare()) + "đ đã hoàn 100% về Ví XanhDi.";
        } else {
            r.setRefundStatus("NONE");
            r.setRefundDestination("WALLET");
            r.setRefundAmount(0L);
            r.setRefundEta(null);
        }

        updateRideInDb(r);
        NotificationStore.push(
                r.getCustomerId(),
                "Chuyến xe #" + r.getRideCode() + " đã bị tài xế hủy",
                "Tài xế " + r.getDriverName() + " đã hủy chuyến. Lý do: " + fullReason + "." + refundText,
                "/customer/rides"
        );
        return true;
    }

    public static synchronized boolean rateDriver(String rideCode, int customerId, int stars, String comment) {
        RideBooking r = findByCode(rideCode);
        if (r == null || r.getCustomerId() != customerId || !"COMPLETED".equals(r.getStatus()) || r.isRated()) {
            return false;
        }
        int validStars = Math.max(1, Math.min(5, stars));
        r.setRated(true);
        r.setRatingStars(validStars);
        r.setRatingComment(comment == null ? "" : comment.trim());

        updateRideInDb(r);
        DriverStore.addRating(r.getDriverId(), validStars);
        NotificationStore.push(
                r.getDriverId(),
                "Khách vừa đánh giá " + validStars + "★ chuyến #" + r.getRideCode(),
                (r.getRatingComment().isEmpty() ? "Cảm ơn tài xế!" : r.getRatingComment()),
                "/driver/waiting-rides"
        );
        return true;
    }

    public static synchronized void processPendingRefunds() {
        String sql = "SELECT ride_code FROM ride_bookings WHERE refund_status = 'PROCESSING' AND refund_eta IS NOT NULL AND refund_eta <= NOW()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<String> dueCodes = new ArrayList<>();
            while (rs.next()) dueCodes.add(rs.getString("ride_code"));

            for (String code : dueCodes) {
                RideBooking r = findByCode(code);
                if (r != null && "PROCESSING".equals(r.getRefundStatus())) {
                    if (isActuallyPaidOnline(r) && r.getRefundAmount() > 0) {
                        r.setRefundStatus("REFUNDED");
                        r.setRefundDestination("WALLET");
                        WalletStore.refundToWallet(r.getCustomerId(), r.getRefundAmount(), r.getRideCode(),
                                "Hoàn 100% tiền hủy chuyến #" + r.getRideCode());
                        NotificationStore.push(
                                r.getCustomerId(),
                                "Hoàn tiền thành công chuyến #" + r.getRideCode(),
                                "Đã hoàn +" + String.format("%,d", r.getRefundAmount()) + "đ về Ví XanhDi.",
                                "/wallet"
                        );
                    } else {
                        r.setRefundStatus("NONE");
                        r.setRefundAmount(0L);
                    }
                    r.setRefundEta(null);
                    updateRideInDb(r);
                }
            }
        } catch (Exception ignored) {
        }
    }

    private static boolean insertRideToDb(RideBooking r) {
        String sql = "INSERT INTO ride_bookings (ride_code, customer_id, customer_name, customer_phone, driver_id, driver_short_name, driver_name, driver_phone, driver_vehicle_name, driver_license_plate, driver_masked_plate, trip_type, vehicle_class, province_name, pickup_address, dropoff_address, distance_km, pickup_time, estimated_end_time, buffer_end_time, note, payment_method, paid_online, voucher_code, voucher_discount, base_fare, ev_discount, total_fare, platform_fee, driver_net_amount, status, settled_to_driver) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, r.getRideCode());
            ps.setInt(2, r.getCustomerId());
            ps.setString(3, r.getCustomerName());
            ps.setString(4, r.getCustomerPhone());
            ps.setInt(5, r.getDriverId());
            ps.setString(6, r.getDriverShortName());
            ps.setString(7, r.getDriverName());
            ps.setString(8, r.getDriverPhone());
            ps.setString(9, r.getDriverVehicleName());
            ps.setString(10, r.getDriverLicensePlate());
            ps.setString(11, r.getDriverMaskedPlate());
            ps.setString(12, r.getTripType());
            ps.setString(13, r.getVehicleClass());
            ps.setString(14, r.getProvinceName());
            ps.setString(15, r.getPickupAddress());
            ps.setString(16, r.getDropoffAddress());
            ps.setInt(17, r.getDistanceKm());
            ps.setTimestamp(18, Timestamp.valueOf(r.getPickupTime()));
            ps.setTimestamp(19, r.getEstimatedEndTime() != null ? Timestamp.valueOf(r.getEstimatedEndTime()) : null);
            ps.setTimestamp(20, r.getBufferEndTime() != null ? Timestamp.valueOf(r.getBufferEndTime()) : null);
            ps.setString(21, r.getNote());
            ps.setString(22, r.getPaymentMethod());
            ps.setInt(23, r.isPaidOnline() ? 1 : 0);
            ps.setString(24, r.getVoucherCode());
            ps.setLong(25, r.getVoucherDiscount());
            ps.setLong(26, r.getBaseFare());
            ps.setLong(27, r.getEvDiscount());
            ps.setLong(28, r.getTotalFare());
            ps.setLong(29, r.getPlatformFee());
            ps.setLong(30, r.getDriverNetAmount());
            ps.setString(31, r.getStatus());
            ps.setInt(32, r.isSettledToDriver() ? 1 : 0);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[RideStore.insertRideToDb] " + e.getMessage());
            return false;
        }
    }

    private static void updateRideInDb(RideBooking r) {
        String sql = "UPDATE ride_bookings SET status=?, settled_to_driver=?, cancelled_by=?, cancel_reason=?, refund_status=?, refund_destination=?, refund_amount=?, refund_eta=?, rated=?, rating_stars=?, rating_comment=? WHERE ride_code=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, r.getStatus());
            ps.setInt(2, r.isSettledToDriver() ? 1 : 0);
            ps.setString(3, r.getCancelledBy());
            ps.setString(4, r.getCancelReason());
            ps.setString(5, r.getRefundStatus());
            ps.setString(6, r.getRefundDestination());
            ps.setLong(7, r.getRefundAmount());
            ps.setTimestamp(8, r.getRefundEta() != null ? Timestamp.valueOf(r.getRefundEta()) : null);
            ps.setInt(9, r.isRated() ? 1 : 0);
            ps.setObject(10, r.getRatingStars());
            ps.setString(11, r.getRatingComment());
            ps.setString(12, r.getRideCode());
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("[RideStore.updateRideInDb] " + e.getMessage());
        }
    }

    private static RideBooking mapRide(ResultSet rs) throws Exception {
        RideBooking r = new RideBooking();
        r.setRideCode(rs.getString("ride_code"));
        r.setCustomerId(rs.getInt("customer_id"));
        r.setCustomerName(rs.getString("customer_name"));
        r.setCustomerPhone(rs.getString("customer_phone"));
        r.setDriverId(rs.getInt("driver_id"));
        r.setDriverShortName(rs.getString("driver_short_name"));
        r.setDriverName(rs.getString("driver_name"));
        r.setDriverPhone(rs.getString("driver_phone"));
        r.setDriverVehicleName(rs.getString("driver_vehicle_name"));
        r.setDriverLicensePlate(rs.getString("driver_license_plate"));
        r.setDriverMaskedPlate(rs.getString("driver_masked_plate"));
        r.setTripType(rs.getString("trip_type"));
        r.setVehicleClass(rs.getString("vehicle_class"));
        r.setProvinceName(rs.getString("province_name"));
        r.setPickupAddress(rs.getString("pickup_address"));
        r.setDropoffAddress(rs.getString("dropoff_address"));
        r.setDistanceKm(rs.getInt("distance_km"));
        if (rs.getTimestamp("pickup_time") != null) r.setPickupTime(rs.getTimestamp("pickup_time").toLocalDateTime());
        if (rs.getTimestamp("estimated_end_time") != null) r.setEstimatedEndTime(rs.getTimestamp("estimated_end_time").toLocalDateTime());
        if (rs.getTimestamp("buffer_end_time") != null) r.setBufferEndTime(rs.getTimestamp("buffer_end_time").toLocalDateTime());
        r.setNote(rs.getString("note"));
        r.setPaymentMethod(rs.getString("payment_method"));
        r.setPaidOnline(rs.getInt("paid_online") == 1);
        r.setVoucherCode(rs.getString("voucher_code"));
        r.setVoucherDiscount(rs.getLong("voucher_discount"));
        r.setBaseFare(rs.getLong("base_fare"));
        r.setEvDiscount(rs.getLong("ev_discount"));
        r.setTotalFare(rs.getLong("total_fare"));
        r.setPlatformFee(rs.getLong("platform_fee"));
        r.setDriverNetAmount(rs.getLong("driver_net_amount"));
        r.setStatus(rs.getString("status"));
        r.setSettledToDriver(rs.getInt("settled_to_driver") == 1);
        r.setCancelledBy(rs.getString("cancelled_by"));
        r.setCancelReason(rs.getString("cancel_reason"));
        r.setRefundStatus(rs.getString("refund_status"));
        r.setRefundDestination(rs.getString("refund_destination"));
        r.setRefundAmount(rs.getLong("refund_amount"));
        if (rs.getTimestamp("refund_eta") != null) r.setRefundEta(rs.getTimestamp("refund_eta").toLocalDateTime());
        r.setRated(rs.getInt("rated") == 1);
        int stars = rs.getInt("rating_stars");
        if (!rs.wasNull()) r.setRatingStars(stars);
        r.setRatingComment(rs.getString("rating_comment"));
        if (rs.getTimestamp("created_at") != null) {
            r.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")));
        }
        return r;
    }

    public static RideBooking findByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM ride_bookings WHERE ride_code = ?")) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRide(rs);
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static List<RideBooking> getBusySlotsForDriver(int driverId) {
        List<RideBooking> list = new ArrayList<>();
        String sql = "SELECT * FROM ride_bookings WHERE driver_id = ? AND status IN ('PENDING_DRIVER', 'ACCEPTED', 'IN_PROGRESS') ORDER BY pickup_time ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRide(rs));
            }
        } catch (Exception ignored) {
        }
        list.sort(Comparator.comparing(RideBooking::getPickupTime));
        return list;
    }

    public static List<RideBooking> findByCustomerId(int customerId) {
        processPendingRefunds();
        List<RideBooking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM ride_bookings WHERE customer_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRide(rs));
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static List<RideBooking> findByDriverId(int driverId) {
        processPendingRefunds();
        List<RideBooking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM ride_bookings WHERE driver_id = ? ORDER BY created_at DESC")) {
            ps.setInt(1, driverId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRide(rs));
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static List<RideBooking> getAllRides() {
        processPendingRefunds();
        List<RideBooking> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM ride_bookings ORDER BY created_at DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRide(rs));
        } catch (Exception ignored) {
        }
        return list;
    }
}