package com.datvathuexe.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class Invoice {
    private String invoiceCode;
    private String orderCode;
    private String issuedAt;
    private String paymentStage;  // FULL_PAYMENT, DEPOSIT_30, REMAINING_70, PAY_AT_PICKUP
    private String paymentMethod; // VNPAY_QR, BANK_TRANSFER, CASH_AT_PICKUP
    private String status;        // PAID, PENDING_PAYMENT, CANCELLED

    private String customerName;
    private String customerPhone;
    private String ownerName;
    private String ownerPhone;
    private String carName;
    private String licensePlate;
    private String scheduleText;

    private long baseAmount;
    private long discountAmount;
    private long insuranceAmount;
    private long deliveryFee;
    private long totalOrderAmount;
    private long paidThisTime;
    private long totalPaidSoFar;
    private long remainingAmount;
    private long ownerNetAmount;     // Số tiền chủ xe thực nhận / đối soát
    private String note;
    
    private String voucherCode;
    private long voucherDiscount;
    private long platformFee;

    public Invoice() {
        this.issuedAt = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getInvoiceCode() { return invoiceCode; }
    public void setInvoiceCode(String invoiceCode) { this.invoiceCode = invoiceCode; }

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }

    public String getIssuedAt() { return issuedAt; }
    public void setIssuedAt(String issuedAt) { this.issuedAt = issuedAt; }

    public String getPaymentStage() { return paymentStage; }
    public void setPaymentStage(String paymentStage) { this.paymentStage = paymentStage; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }

    public String getOwnerPhone() { return ownerPhone; }
    public void setOwnerPhone(String ownerPhone) { this.ownerPhone = ownerPhone; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getLicensePlate() { return licensePlate; }
    public void setLicensePlate(String licensePlate) { this.licensePlate = licensePlate; }

    public String getScheduleText() { return scheduleText; }
    public void setScheduleText(String scheduleText) { this.scheduleText = scheduleText; }

    public long getBaseAmount() { return baseAmount; }
    public void setBaseAmount(long baseAmount) { this.baseAmount = baseAmount; }

    public long getDiscountAmount() { return discountAmount; }
    public void setDiscountAmount(long discountAmount) { this.discountAmount = discountAmount; }

    public long getInsuranceAmount() { return insuranceAmount; }
    public void setInsuranceAmount(long insuranceAmount) { this.insuranceAmount = insuranceAmount; }

    public long getDeliveryFee() { return deliveryFee; }
    public void setDeliveryFee(long deliveryFee) { this.deliveryFee = deliveryFee; }

    public long getTotalOrderAmount() { return totalOrderAmount; }
    public void setTotalOrderAmount(long totalOrderAmount) { this.totalOrderAmount = totalOrderAmount; }

    public long getPaidThisTime() { return paidThisTime; }
    public void setPaidThisTime(long paidThisTime) { this.paidThisTime = paidThisTime; }

    public long getTotalPaidSoFar() { return totalPaidSoFar; }
    public void setTotalPaidSoFar(long totalPaidSoFar) { this.totalPaidSoFar = totalPaidSoFar; }

    public long getRemainingAmount() { return remainingAmount; }
    public void setRemainingAmount(long remainingAmount) { this.remainingAmount = remainingAmount; }

    public long getOwnerNetAmount() { return ownerNetAmount; }
    public void setOwnerNetAmount(long ownerNetAmount) { this.ownerNetAmount = ownerNetAmount; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
    
    public String getVoucherCode() { return voucherCode; }
    public void setVoucherCode(String voucherCode) { this.voucherCode = voucherCode; }

    public long getVoucherDiscount() { return voucherDiscount; }
    public void setVoucherDiscount(long voucherDiscount) { this.voucherDiscount = voucherDiscount; }

    public long getPlatformFee() { return platformFee; }
    public void setPlatformFee(long platformFee) { this.platformFee = platformFee; }
    public String getPaymentStageLabel() {
        if ("FULL_PAYMENT".equals(paymentStage)) return "Thanh toán đủ 100%";
        if ("DEPOSIT_30".equals(paymentStage)) return "Đặt cọc giữ xe (30%)";
        if ("REMAINING_70".equals(paymentStage)) return "Thanh toán phần còn lại (70%)";
        if ("PAY_AT_PICKUP".equals(paymentStage)) return "Thanh toán khi nhận xe";
        return paymentStage;
    }

    public String getPaymentMethodLabel() {
        if ("CASH_AT_PICKUP".equals(paymentMethod)) return "Thanh toán trực tiếp khi nhận xe";
        if ("BANK_TRANSFER".equals(paymentMethod)) return "Chuyển khoản ngân hàng";
        if ("WALLET".equals(paymentMethod)) return "Ví điện tử XanhDi";
        return "QR / Ví điện tử";
    }
    
    
}