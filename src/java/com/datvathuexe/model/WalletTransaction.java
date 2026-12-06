package com.datvathuexe.model;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class WalletTransaction {
    private String txCode;
    private int userId;
    private String type; // TOPUP, WITHDRAW, PAYMENT, REFUND, ESCROW_IN, ESCROW_RELEASE, PLATFORM_FEE
    private long amount; // Số dương = cộng, số âm = trừ
    private long balanceAfter;
    private String orderCode;
    private String description;
    private String createdAt;

    public WalletTransaction() {
        this.createdAt = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm"));
    }

    public String getTxCode() { return txCode; }
    public void setTxCode(String txCode) { this.txCode = txCode; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getType() { return type; }
    public void setType(String type) { this.type = type; }

    public long getAmount() { return amount; }
    public void setAmount(long amount) { this.amount = amount; }

    public long getBalanceAfter() { return balanceAfter; }
    public void setBalanceAfter(long balanceAfter) { this.balanceAfter = balanceAfter; }

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getCreatedAt() { return createdAt; }
    public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }

    public String getTypeLabel() {
        switch (type) {
            case "TOPUP": return "Nạp tiền vào ví";
            case "WITHDRAW": return "Rút tiền về ngân hàng";
            case "PAYMENT": return "Thanh toán đơn thuê";
            case "REFUND": return "Hoàn tiền đơn hàng";
            case "ESCROW_IN": return "Tạm giữ doanh thu (Escrow)";
            case "ESCROW_RELEASE": return "Giải ngân doanh thu";
            case "PLATFORM_FEE": return "Khấu trừ phí sàn (10%)";
            default: return type;
        }
    }
}