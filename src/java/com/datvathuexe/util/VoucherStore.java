package com.datvathuexe.util;

import com.datvathuexe.model.Voucher;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class VoucherStore {

    public static class VoucherResult {
        public final boolean valid;
        public final long discountAmount;
        public final String message;

        public VoucherResult(boolean valid, long discountAmount, String message) {
            this.valid = valid;
            this.discountAmount = discountAmount;
            this.message = message;
        }
    }

    public static List<Voucher> getAll() {
        List<Voucher> list = new ArrayList<>();
        String sql = "SELECT code, title, payment_channel, discount_type, discount_value, max_discount, min_order_amount, description "
                + "FROM vouchers WHERE active = 1 ORDER BY code ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Voucher(
                        rs.getString("code"),
                        rs.getString("title"),
                        rs.getString("payment_channel"),
                        rs.getString("discount_type"),
                        rs.getLong("discount_value"),
                        rs.getLong("max_discount"),
                        rs.getLong("min_order_amount"),
                        rs.getString("description")
                ));
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    public static Voucher findByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        String normalized = code.trim().toUpperCase();
        String sql = "SELECT code, title, payment_channel, discount_type, discount_value, max_discount, min_order_amount, description "
                + "FROM vouchers WHERE UPPER(code) = ? AND active = 1 LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, normalized);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Voucher(
                            rs.getString("code"),
                            rs.getString("title"),
                            rs.getString("payment_channel"),
                            rs.getString("discount_type"),
                            rs.getLong("discount_value"),
                            rs.getLong("max_discount"),
                            rs.getLong("min_order_amount"),
                            rs.getString("description")
                    );
                }
            }
        } catch (Exception ignored) {
        }
        return null;
    }

    public static VoucherResult validateAndCalc(String code, String paymentChannel,
                                              long baseFare, long existingDiscount, long subtotalAfterEv) {
        // Không nhập / không gắn mã voucher -> hợp lệ và giảm 0đ
        if (code == null || code.trim().isEmpty()) {
            return new VoucherResult(true, 0L, "");
        }

        Voucher v = findByCode(code);
        if (v == null) {
            return new VoucherResult(false, 0L, "Mã voucher không tồn tại hoặc đã hết hạn.");
        }
        if (paymentChannel == null || !v.getPaymentChannel().equalsIgnoreCase(paymentChannel.trim())) {
            String needLabel = "WALLET".equalsIgnoreCase(v.getPaymentChannel())
                    ? "Ví điện tử XanhDi"
                    : "Ngân hàng / VietQR";
            return new VoucherResult(false, 0L, "Mã " + v.getCode() + " chỉ áp dụng khi thanh toán qua " + needLabel + ".");
        }
        if (subtotalAfterEv < v.getMinOrderAmount()) {
            return new VoucherResult(false, 0L,
                    "Đơn cần tối thiểu " + String.format("%,d", v.getMinOrderAmount()) + "đ để áp dụng mã " + v.getCode() + ".");
        }

        long rawDiscount;
        if ("PERCENT".equalsIgnoreCase(v.getDiscountType())) {
            rawDiscount = Math.round(subtotalAfterEv * (v.getValue() / 100.0));
            if (v.getMaxDiscount() > 0) {
                rawDiscount = Math.min(rawDiscount, v.getMaxDiscount());
            }
        } else {
            rawDiscount = v.getValue();
        }

        // Chặn trần tổng giảm giá tối đa 50% cước gốc theo quy định khuyến mại
        long maxPromoAllowed = Math.max(0L, Math.round(baseFare * 0.50) - existingDiscount);
        long finalDiscount = Math.max(0L, Math.min(rawDiscount, Math.min(maxPromoAllowed, subtotalAfterEv)));

        return new VoucherResult(true, finalDiscount, "Áp dụng thành công mã " + v.getCode() + ".");
    }
}
