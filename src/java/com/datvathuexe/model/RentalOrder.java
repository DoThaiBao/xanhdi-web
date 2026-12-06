package com.datvathuexe.model;

import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class RentalOrder {
    private String orderCode;
    private int carId;
    private String carName;
    private String licensePlate;
    private String fuelType;
    private String provinceName;

    private int ownerId;
    private String ownerName;
    private String ownerPhone;

    private int customerId;
    private String customerName;
    private String customerPhone;
    private String customerIdNumber;
    private String customerLicenseNo;

    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private int rentalDays;
    private String deliveryMode;  // SELF_PICKUP, HOME_DELIVERY
    private String deliveryAddress;

    private String paymentPlan;   // FULL, DEPOSIT, AT_PICKUP
    private String status;        // PENDING_OWNER, CONFIRMED, IN_PROGRESS, COMPLETED, REJECTED, CANCELLED

    private long baseAmount;
    private long discountAmount;
    private long insuranceAmount;
    private long deliveryFee;
    private long totalAmount;
    private long depositRequired;
    private long paidAmount;
    private long remainingAmount;
    private long ownerNetAmount;

    private String voucherCode;
    private long voucherDiscount;
    private long platformFee;
    private String paymentChannel; // WALLET, BANK, CASH_AT_PICKUP
    private boolean settledToOwner;

    private String cancelledBy;                  // CUSTOMER, OWNER
    private String cancelReason;
    private String refundStatus = "NONE";        // NONE, PROCESSING, REFUNDED
    private String refundDestination = "WALLET"; // WALLET, BANK
    private long refundAmount;
    private LocalDateTime refundEta;

    private String createdAt;
    private List<Invoice> invoices = new ArrayList<>();

    public RentalOrder() {
        this.createdAt = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }

    public int getCarId() { return carId; }
    public void setCarId(int carId) { this.carId = carId; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getFuelType() { return fuelType; }
    public void setFuelType(String fuelType) { this.fuelType = fuelType; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }

    public String getOwnerPhone() { return ownerPhone; }
    public void setOwnerPhone(String ownerPhone) { this.ownerPhone = ownerPhone; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getCustomerIdNumber() { return customerIdNumber; }
    public void setCustomerIdNumber(String customerIdNumber) { this.customerIdNumber = customerIdNumber; }

    public String getCustomerLicenseNo() { return customerLicenseNo; }
    public void setCustomerLicenseNo(String customerLicenseNo) { this.customerLicenseNo = customerLicenseNo; }

    public LocalDateTime getStartTime() { return startTime; }
    public void setStartTime(LocalDateTime startTime) { this.startTime = startTime; }

    public LocalDateTime getEndTime() { return endTime; }
    public void setEndTime(LocalDateTime endTime) { this.endTime = endTime; }

    public String getStartTimeFormatted() {
        return startTime == null ? "" : startTime.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getEndTimeFormatted() {
        return endTime == null ? "" : endTime.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public int getRentalDays() { return rentalDays; }
    public void setRentalDays(int rentalDays) { this.rentalDays = rentalDays; }

    public String getDeliveryMode() { return deliveryMode; }
    public void setDeliveryMode(String deliveryMode) { this.deliveryMode = deliveryMode; }

    public String getDeliveryAddress() { return deliveryAddress; }
    public void setDeliveryAddress(String deliveryAddress) { this.deliveryAddress = deliveryAddress; }

    public String getPaymentPlan() { return paymentPlan; }
    public void setPaymentPlan(String paymentPlan) { this.paymentPlan = paymentPlan; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public long getBaseAmount() { return baseAmount; }
    public void setBaseAmount(long baseAmount) { this.baseAmount = baseAmount; }

    public long getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(long discountAmount) { this.discountAmount = discountAmount; }

    public long getInsuranceAmount() { return insuranceAmount; }
    public void setInsuranceAmount(long insuranceAmount) { this.insuranceAmount = insuranceAmount; }

    public long getDeliveryFee() { return deliveryFee; }
    public void setDeliveryFee(long deliveryFee) { this.deliveryFee = deliveryFee; }

    public long getTotalAmount() { return totalAmount; }
    public void setTotalAmount(long totalAmount) { this.totalAmount = totalAmount; }

    public long getDepositRequired() { return depositRequired; }
    public void setDepositRequired(long depositRequired) { this.depositRequired = depositRequired; }

    public long getPaidAmount() { return paidAmount; }
    public void setPaidAmount(long paidAmount) { this.paidAmount = paidAmount; }

    public long getRemainingAmount() { return remainingAmount; }
    public void setRemainingAmount(long remainingAmount) { this.remainingAmount = remainingAmount; }

    public long getOwnerNetAmount() { return ownerNetAmount; }
    public void setOwnerNetAmount(long ownerNetAmount) { this.ownerNetAmount = ownerNetAmount; }

    public String getVoucherCode() { return voucherCode; }
    public void setVoucherCode(String voucherCode) { this.voucherCode = voucherCode; }

    public long getVoucherDiscount() { return voucherDiscount; }
    public void setVoucherDiscount(long voucherDiscount) { this.voucherDiscount = voucherDiscount; }

    public long getPlatformFee() { return platformFee; }
    public void setPlatformFee(long platformFee) { this.platformFee = platformFee; }

    public String getPaymentChannel() { return paymentChannel; }
    public void setPaymentChannel(String paymentChannel) { this.paymentChannel = paymentChannel; }

    public boolean isSettledToOwner() { return settledToOwner; }
    public void setSettledToOwner(boolean settledToOwner) { this.settledToOwner = settledToOwner; }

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

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public List<Invoice> getInvoices() { return invoices; }
    public void setInvoices(List<Invoice> invoices) { this.invoices = invoices; }

    public String getRefundEtaFormatted() {
        return refundEta == null ? "" : refundEta.format(DateTimeFormatter.ofPattern("HH:mm:ss dd/MM/yyyy"));
    }

    public long getRefundRemainingSeconds() {
        if (!"PROCESSING".equals(refundStatus) || refundEta == null) return 0;
        long sec = Duration.between(LocalDateTime.now(), refundEta).getSeconds();
        return Math.max(0, sec);
    }

    public String getRefundStatusLabel() {
        if ("PROCESSING".equals(refundStatus)) return "Đang đối soát & hoàn tiền";
        if ("REFUNDED".equals(refundStatus)) return "Đã hoàn tiền 100%";
        return "Không phát sinh hoàn tiền";
    }

    public String getRefundDestinationLabel() {
        return "BANK".equals(refundDestination) ? "Tài khoản Ngân hàng" : "Ví điện tử XanhDi";
    }

    public String getPaymentPlanLabel() {
        if ("FULL".equals(paymentPlan)) return "Trả đủ 100%";
        if ("DEPOSIT".equals(paymentPlan)) return "Đặt cọc 30% + Trả nốt khi nhận xe";
        return "Tới nơi mới thanh toán";
    }

    public String getStatusLabel() {
        switch (status) {
            case "PENDING_OWNER": return "Chờ chủ xe duyệt";
            case "AWAITING_DEPOSIT": return "Chờ thanh toán cọc";
            case "CONFIRMED": return "Đã xác nhận lịch";
            case "IN_PROGRESS": return "Đang thuê xe";
            case "COMPLETED": return "Đã hoàn thành";
            case "REJECTED": return "Chủ xe từ chối";
            case "CANCELLED":
                if ("OWNER".equals(cancelledBy)) return "Chủ xe đã hủy";
                return "Khách đã hủy";
            default: return status;
        }
    }
}