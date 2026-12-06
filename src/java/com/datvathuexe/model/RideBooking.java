package com.datvathuexe.model;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class RideBooking {
    private String rideCode;

    private int customerId;
    private String customerName;
    private String customerPhone;

    private int driverId;
    private String driverShortName;
    private String driverName;
    private String driverPhone;
    private String driverVehicleName;
    private String driverLicensePlate;
    private String driverMaskedPlate;

    private String tripType;      // ONE_WAY, ROUND_TRIP, AIRPORT
    private String vehicleClass;  // EV_4, EV_7, GAS_7
    private String provinceName;
    private String pickupAddress;
    private String dropoffAddress;
    private int distanceKm;
    private LocalDateTime pickupTime;
    private LocalDateTime estimatedEndTime; // Giờ dự kiến trả khách
    private LocalDateTime bufferEndTime;    // Giờ tài xế rảnh lại (đã tính quay đầu + sạc pin)
    private String note;

    private String paymentMethod; // WALLET, BANK, CASH
    private boolean paidOnline;
    private String voucherCode;
    private long voucherDiscount;

    private long baseFare;
    private long evDiscount;
    private long totalFare;
    private long platformFee;
    private long driverNetAmount;

    // PENDING_DRIVER (chờ tài xế đích danh xác nhận), ACCEPTED, IN_PROGRESS, COMPLETED, REJECTED, CANCELLED
    private String status;
    private boolean settledToDriver;

    private String cancelledBy;                  // CUSTOMER, DRIVER
    private String cancelReason;
    private String refundStatus = "NONE";        // NONE, PROCESSING, REFUNDED
    private String refundDestination = "WALLET"; // WALLET, BANK
    private long refundAmount;
    private LocalDateTime refundEta;

    // Đánh giá chất lượng sau chuyến đi
    private boolean rated;
    private int ratingStars;
    private String ratingComment;

    private String createdAt;

    public RideBooking() {
        this.createdAt = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getRideCode() { return rideCode; }
    public void setRideCode(String rideCode) { this.rideCode = rideCode; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public int getDriverId() { return driverId; }
    public void setDriverId(int driverId) { this.driverId = driverId; }

    public String getDriverShortName() { return driverShortName; }
    public void setDriverShortName(String driverShortName) { this.driverShortName = driverShortName; }

    public String getDriverName() { return driverName; }
    public void setDriverName(String driverName) { this.driverName = driverName; }

    public String getDriverPhone() { return driverPhone; }
    public void setDriverPhone(String driverPhone) { this.driverPhone = driverPhone; }

    public String getDriverVehicleName() { return driverVehicleName; }
    public void setDriverVehicleName(String driverVehicleName) { this.driverVehicleName = driverVehicleName; }

    public String getDriverLicensePlate() { return driverLicensePlate; }
    public void setDriverLicensePlate(String driverLicensePlate) { this.driverLicensePlate = driverLicensePlate; }

    public String getDriverMaskedPlate() { return driverMaskedPlate; }
    public void setDriverMaskedPlate(String driverMaskedPlate) { this.driverMaskedPlate = driverMaskedPlate; }

    public String getTripType() { return tripType; }
    public void setTripType(String tripType) { this.tripType = tripType; }

    public String getVehicleClass() { return vehicleClass; }
    public void setVehicleClass(String vehicleClass) { this.vehicleClass = vehicleClass; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public String getPickupAddress() { return pickupAddress; }
    public void setPickupAddress(String pickupAddress) { this.pickupAddress = pickupAddress; }

    public String getDropoffAddress() { return dropoffAddress; }
    public void setDropoffAddress(String dropoffAddress) { this.dropoffAddress = dropoffAddress; }

    public int getDistanceKm() { return distanceKm; }
    public void setDistanceKm(int distanceKm) { this.distanceKm = distanceKm; }

    public LocalDateTime getPickupTime() { return pickupTime; }
    public void setPickupTime(LocalDateTime pickupTime) { this.pickupTime = pickupTime; }

    public LocalDateTime getEstimatedEndTime() { return estimatedEndTime; }
    public void setEstimatedEndTime(LocalDateTime estimatedEndTime) { this.estimatedEndTime = estimatedEndTime; }

    public LocalDateTime getBufferEndTime() { return bufferEndTime; }
    public void setBufferEndTime(LocalDateTime bufferEndTime) { this.bufferEndTime = bufferEndTime; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public boolean isPaidOnline() { return paidOnline; }
    public void setPaidOnline(boolean paidOnline) { this.paidOnline = paidOnline; }

    public String getVoucherCode() { return voucherCode; }
    public void setVoucherCode(String voucherCode) { this.voucherCode = voucherCode; }

    public long getVoucherDiscount() { return voucherDiscount; }
    public void setVoucherDiscount(long voucherDiscount) { this.voucherDiscount = voucherDiscount; }

    public long getBaseFare() { return baseFare; }
    public void setBaseFare(long baseFare) { this.baseFare = baseFare; }

    public long getEvDiscount() { return evDiscount; }
    public void setEvDiscount(long evDiscount) { this.evDiscount = evDiscount; }

    public long getTotalFare() { return totalFare; }
    public void setTotalFare(long totalFare) { this.totalFare = totalFare; }

    public long getPlatformFee() { return platformFee; }
    public void setPlatformFee(long platformFee) { this.platformFee = platformFee; }

    public long getDriverNetAmount() { return driverNetAmount; }
    public void setDriverNetAmount(long driverNetAmount) { this.driverNetAmount = driverNetAmount; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public boolean isSettledToDriver() { return settledToDriver; }
    public void setSettledToDriver(boolean settledToDriver) { this.settledToDriver = settledToDriver; }

    public String getCancelledBy() { return cancelledBy; }
    public void setCancelledBy(String cancelledBy) { this.cancelledBy = cancelledBy; }

    public String getCancelReason() { return cancelReason; }
    public void setCancelReason(String cancelReason) { this.cancelReason = cancelReason; }

    public String getRefundStatus() { return refundStatus; }
    public void setRefundStatus(String refundStatus) { this.refundStatus = refundStatus; }

    public String getRefundDestination() { return refundDestination; }
    public void setRefundDestination(String refundDestination) { this.refundDestination = refundDestination; }

    public long getRefundAmount() { return refundAmount; }
    public void setRefundAmount(long refundAmount) { this.refundAmount = refundAmount; }

    public LocalDateTime getRefundEta() { return refundEta; }
    public void setRefundEta(LocalDateTime refundEta) { this.refundEta = refundEta; }

    public boolean isRated() { return rated; }
    public void setRated(boolean rated) { this.rated = rated; }

    public int getRatingStars() { return ratingStars; }
    public void setRatingStars(int ratingStars) { this.ratingStars = ratingStars; }

    public String getRatingComment() { return ratingComment; }
    public void setRatingComment(String ratingComment) { this.ratingComment = ratingComment; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public boolean isContactRevealed() {
        return "ACCEPTED".equals(status) || "IN_PROGRESS".equals(status) || "COMPLETED".equals(status);
    }

    public String getPickupTimeFormatted() {
        return pickupTime == null ? "" : pickupTime.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
    }

    public String getEstimatedEndFormatted() {
        return estimatedEndTime == null ? "" : estimatedEndTime.format(DateTimeFormatter.ofPattern("HH:mm dd/MM/yyyy"));
    }

    public String getSlotRangeText() {
        if (pickupTime == null || bufferEndTime == null) return "";
        DateTimeFormatter tf = DateTimeFormatter.ofPattern("HH:mm");
        DateTimeFormatter df = DateTimeFormatter.ofPattern("dd/MM");
        return pickupTime.format(tf) + " – " + bufferEndTime.format(tf) + " (" + pickupTime.format(df) + ")";
    }

    public long getRefundRemainingSeconds() {
        if (!"PROCESSING".equals(refundStatus) || refundEta == null) return 0;
        return Math.max(0, Duration.between(LocalDateTime.now(), refundEta).getSeconds());
    }

    public String getTripTypeLabel() {
        if ("ROUND_TRIP".equals(tripType)) return "Khứ hồi (trong ngày)";
        if ("AIRPORT".equals(tripType)) return "Đưa đón sân bay";
        return "Một chiều";
    }

    public String getVehicleClassLabel() {
        if ("EV_4".equals(vehicleClass)) return "Xe điện 4 chỗ (-15%)";
        if ("EV_7".equals(vehicleClass)) return "Xe điện 7 chỗ (-15%)";
        return "Xe xăng 7 chỗ";
    }

    public String getPaymentMethodLabel() {
        if ("WALLET".equals(paymentMethod)) return "Ví điện tử XanhDi";
        if ("BANK".equals(paymentMethod)) return "Chuyển khoản / VietQR";
        return "Tiền mặt cho tài xế";
    }

    public String getRefundDestinationLabel() {
        return "BANK".equals(refundDestination) ? "Tài khoản Ngân hàng" : "Ví điện tử XanhDi";
    }

    public String getRefundStatusLabel() {
        if ("PROCESSING".equals(refundStatus)) return "Đang đối soát & hoàn tiền";
        if ("REFUNDED".equals(refundStatus)) return "Đã hoàn tiền 100%";
        return "Không phát sinh hoàn tiền";
    }

    public String getStatusLabel() {
        switch (status) {
            case "PENDING_DRIVER": return "Chờ tài xế xác nhận";
            case "ACCEPTED": return "Tài xế đã xác nhận";
            case "IN_PROGRESS": return "Đang di chuyển";
            case "COMPLETED": return "Đã hoàn thành";
            case "REJECTED": return "Tài xế từ chối";
            case "CANCELLED":
                return "DRIVER".equals(cancelledBy) ? "Tài xế đã hủy" : "Khách đã hủy";
            default: return status;
        }
    }
}