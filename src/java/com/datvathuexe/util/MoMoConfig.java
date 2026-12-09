package com.datvathuexe.util;

import java.nio.charset.StandardCharsets;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

public class MoMoConfig {

    // Endpoint chính thức môi trường Test/Sandbox của MoMo Developer v2
    public static final String CREATE_ENDPOINT = resolve("MOMO_CREATE_URL", "https://test-payment.momo.vn/v2/gateway/api/create");
    public static final String QUERY_ENDPOINT  = resolve("MOMO_QUERY_URL",  "https://test-payment.momo.vn/v2/gateway/api/query");

    // Bộ key Sandbox mặc định công khai của MoMo (nên thay bằng key riêng của bạn qua biến môi trường hoặc sửa trực tiếp tại đây)
    public static final String PARTNER_CODE = resolve("MOMO_PARTNER_CODE", "MOMO");
    public static final String ACCESS_KEY   = resolve("MOMO_ACCESS_KEY",   "F8BBA842ECF85");
    public static final String SECRET_KEY   = resolve("MOMO_SECRET_KEY",   "K951B6PE1waDMi640xX08PD3vg6EkVlz");

    // Tùy chọn: đặt domain công khai (VD: https://xanhdi.io.vn hoặc link ngrok) để MoMo gửi IPN được ngay cả khi dev local
    public static final String PUBLIC_BASE_URL = resolve("MOMO_PUBLIC_BASE_URL", "");

    // Hạn mức chuẩn MoMo: tối thiểu 1.000đ, tối đa 50.000.000đ mỗi giao dịch
    public static final long MIN_AMOUNT = 1_000L;
    public static final long MAX_AMOUNT = 50_000_000L;

    private static String resolve(String key, String defVal) {
        String prop = System.getProperty(key);
        if (prop != null && !prop.trim().isEmpty()) return prop.trim();
        String env = System.getenv(key);
        if (env != null && !env.trim().isEmpty()) return env.trim();
        return defVal;
    }

    /** Ký HMAC-SHA256 xuất chuỗi hex thường 64 ký tự đúng chuẩn MoMo v2 */
    public static String signHmacSha256(String rawData) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(SECRET_KEY.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] bytes = mac.doFinal(rawData.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(bytes.length * 2);
            for (byte b : bytes) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi tạo chữ ký HMAC-SHA256 MoMo", e);
        }
    }

    /** So sánh chữ ký theo thời gian hằng (chống timing attack) */
    public static boolean secureEquals(String expected, String actual) {
        if (expected == null || actual == null) return false;
        byte[] a = expected.trim().toLowerCase().getBytes(StandardCharsets.UTF_8);
        byte[] b = actual.trim().toLowerCase().getBytes(StandardCharsets.UTF_8);
        if (a.length != b.length) return false;
        int diff = 0;
        for (int i = 0; i < a.length; i++) {
            diff |= (a[i] ^ b[i]);
        }
        return diff == 0;
    }

    /** Chuỗi rawSignature cho API /v2/gateway/api/create (đúng thứ tự alphabet a-z) */
    public static String buildCreateRawSignature(long amount, String extraData, String ipnUrl,
                                                 String orderId, String orderInfo,
                                                 String redirectUrl, String requestId, String requestType) {
        return "accessKey=" + ACCESS_KEY
                + "&amount=" + amount
                + "&extraData=" + nonNull(extraData)
                + "&ipnUrl=" + ipnUrl
                + "&orderId=" + orderId
                + "&orderInfo=" + orderInfo
                + "&partnerCode=" + PARTNER_CODE
                + "&redirectUrl=" + redirectUrl
                + "&requestId=" + requestId
                + "&requestType=" + requestType;
    }

    /** Chuỗi rawSignature cho API /v2/gateway/api/query */
    public static String buildQueryRawSignature(String orderId, String requestId) {
        return "accessKey=" + ACCESS_KEY
                + "&orderId=" + orderId
                + "&partnerCode=" + PARTNER_CODE
                + "&requestId=" + requestId;
    }

    /** Chuỗi rawSignature để xác thực IPN Webhook & Return URL từ MoMo (13 trường) */
    public static String buildIpnRawSignature(String amount, String extraData, String message,
                                              String orderId, String orderInfo, String orderType,
                                              String partnerCode, String payType, String requestId,
                                              String responseTime, String resultCode, String transId) {
        return "accessKey=" + ACCESS_KEY
                + "&amount=" + nonNull(amount)
                + "&extraData=" + nonNull(extraData)
                + "&message=" + nonNull(message)
                + "&orderId=" + nonNull(orderId)
                + "&orderInfo=" + nonNull(orderInfo)
                + "&orderType=" + nonNull(orderType)
                + "&partnerCode=" + nonNull(partnerCode)
                + "&payType=" + nonNull(payType)
                + "&requestId=" + nonNull(requestId)
                + "&responseTime=" + nonNull(responseTime)
                + "&resultCode=" + nonNull(resultCode)
                + "&transId=" + nonNull(transId);
    }

    public static String escJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", " ")
                .replace("\r", " ")
                .replace("\t", " ");
    }

    /** Trích xuất giá trị chuỗi từ JSON phẳng của MoMo */
    public static String extractJsonString(String json, String key) {
        if (json == null || key == null) return "";
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"");
        Matcher m = p.matcher(json);
        if (m.find()) {
            return unescapeJson(m.group(1));
        }
        return "";
    }

    /** Trích xuất giá trị số (hoặc chuỗi chứa số) từ JSON của MoMo */
    public static String extractJsonValue(String json, String key) {
        String str = extractJsonString(json, key);
        if (!str.isEmpty()) return str;
        if (json == null || key == null) return "";
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*(-?\\d+(?:\\.\\d+)?)");
        Matcher m = p.matcher(json);
        return m.find() ? m.group(1) : "";
    }

    public static int extractJsonInt(String json, String key, int defVal) {
        String val = extractJsonValue(json, key);
        if (val.isEmpty()) return defVal;
        try {
            return Integer.parseInt(val);
        } catch (NumberFormatException e) {
            return defVal;
        }
    }

    public static long extractJsonLong(String json, String key, long defVal) {
        String val = extractJsonValue(json, key);
        if (val.isEmpty()) return defVal;
        try {
            return Long.parseLong(val);
        } catch (NumberFormatException e) {
            return defVal;
        }
    }

    private static String unescapeJson(String s) {
        StringBuilder out = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < s.length()) {
                char n = s.charAt(++i);
                switch (n) {
                    case '"': out.append('"'); break;
                    case '\\': out.append('\\'); break;
                    case '/': out.append('/'); break;
                    case 'n': out.append('\n'); break;
                    case 'r': out.append('\r'); break;
                    case 't': out.append('\t'); break;
                    case 'u':
                        if (i + 4 < s.length()) {
                            String hex = s.substring(i + 1, i + 5);
                            try {
                                out.append((char) Integer.parseInt(hex, 16));
                                i += 4;
                            } catch (NumberFormatException e) {
                                out.append("\\u");
                            }
                        }
                        break;
                    default: out.append(n); break;
                }
            } else {
                out.append(c);
            }
        }
        return out.toString();
    }

    private static String nonNull(String s) {
        return s == null ? "" : s;
    }
}