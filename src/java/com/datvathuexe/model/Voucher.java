package com.datvathuexe.model;

public class Voucher {
    private String code;
    private String title;
    private String paymentChannel; // WALLET hoặc BANK
    private String discountType;   // FIXED hoặc PERCENT
    private long value;            // Số tiền cố định hoặc % giảm
    private long maxDiscount;      // Trần giảm tối đa (cho PERCENT)
    private long minOrderAmount;   // Đơn tối thiểu để áp dụng
    private String description;

    public Voucher(String code, String title, String paymentChannel, String discountType,
                   long value, long maxDiscount, long minOrderAmount, String description) {
        this.code = code;
        this.title = title;
        this.paymentChannel = paymentChannel;
        this.discountType = discountType;
        this.value = value;
        this.maxDiscount = maxDiscount;
        this.minOrderAmount = minOrderAmount;
        this.description = description;
    }

    public String getCode() { return code; }
    public String getTitle() { return title; }
    public String getPaymentChannel() { return paymentChannel; }
    public String getDiscountType() { return discountType; }
    public long getValue() { return value; }
    public long getMaxDiscount() { return maxDiscount; }
    public long getMinOrderAmount() { return minOrderAmount; }
    public String getDescription() { return description; }
}