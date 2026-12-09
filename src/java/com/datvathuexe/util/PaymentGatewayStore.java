package com.datvathuexe.util;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

public class PaymentGatewayStore {

    private static final String SECRET_KEY = resolveSecret();
    private static final Map<String, PaymentSession> SESSIONS = new ConcurrentHashMap<>();

    public static class PaymentSession {
        public String paymentCode;
        public int userId;
        public String userName;
        public String type; // CHECKOUT, TOPUP, WITHDRAW
        public long amount;
        public String description;
        public String status; // PENDING, PAID, CANCELLED, EXPIRED
        public LocalDateTime createdAt;
        public LocalDateTime expiresAt;
        public String redirectUrl;
        public String resultMessage;
        public Map<String, Object> metadata;

        public boolean isExpired() {
            return expiresAt != null && LocalDateTime.now().isAfter(expiresAt);
        }
    }

    private static String resolveSecret() {
        String env = System.getenv("PAY_SECRET_KEY");
        return (env != null && !env.trim().isEmpty()) ? env.trim() : "XANHDI_DEV_SANDBOX_SECRET_2026";
    }

    public static PaymentSession createSession(int userId, String userName, String type,
                                               long amount, String description,
                                               Map<String, Object> metadata) {
        PaymentSession s = new PaymentSession();
        s.paymentCode = "XD-" + type.substring(0, 3) + "-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        s.userId = userId;
        s.userName = userName;
        s.type = type;
        s.amount = amount;
        s.description = description;
        s.status = "PENDING";
        s.createdAt = LocalDateTime.now();
        s.expiresAt = s.createdAt.plusMinutes(5);
        s.metadata = metadata;
        SESSIONS.put(s.paymentCode, s);
        return s;
    }

    public static PaymentSession find(String paymentCode) {
        if (paymentCode == null || paymentCode.trim().isEmpty()) return null;
        PaymentSession s = SESSIONS.get(paymentCode.trim());
        if (s != null && "PENDING".equals(s.status) && s.isExpired()) {
            s.status = "EXPIRED";
            s.resultMessage = "Phiên giao dịch QR đã hết hạn (5 phút). Vui lòng tạo mã mới.";
        }
        return s;
    }

    public static String signHmacSha256(String data) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(SECRET_KEY.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] raw = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder();
            for (byte b : raw) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi ký HMAC-SHA256", e);
        }
    }

    public static boolean verifySignature(String paymentCode, String action, long amount, String signature) {
        if (signature == null || signature.isEmpty()) return false;
        String payload = paymentCode + "|" + action + "|" + amount;
        String expected = signHmacSha256(payload);
        return expected.equalsIgnoreCase(signature.trim());
    }
}