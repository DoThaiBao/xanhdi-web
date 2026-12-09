package com.datvathuexe.util;

import java.nio.charset.StandardCharsets;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

public class ZaloPayConfig {

    public static final String CREATE_ENDPOINT = resolve(
            "ZALOPAY_CREATE_URL", "https://sb-openapi.zalopay.vn/v2/create");
    public static final String QUERY_ENDPOINT = resolve(
            "ZALOPAY_QUERY_URL", "https://sb-openapi.zalopay.vn/v2/query");

    // Bộ thông tin Sandbox mặc định công khai của ZaloPay (thay bằng bộ riêng qua env/property nếu có)
    public static final int APP_ID = parseInt(resolve("ZALOPAY_APP_ID", "2553"), 2553);
    public static final String KEY1 = resolve("ZALOPAY_KEY1", "PcY4iZIKFCIdgZvA6ueMcMHHUbRLYjPL");
    public static final String KEY2 = resolve("ZALOPAY_KEY2", "kLtgPl8YESDmyABkQgeZByOUJsbcpNI2");

    public static final String PUBLIC_BASE_URL = resolve("ZALOPAY_PUBLIC_BASE_URL", "");
    public static final ZoneId VN_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private static final DateTimeFormatter YYMMDD_FMT = DateTimeFormatter.ofPattern("yyMMdd");

    public static final long MIN_AMOUNT = 1_000L;
    public static final long MAX_AMOUNT = 50_000_000L;

    private static String resolve(String key, String defVal) {
        String prop = System.getProperty(key);
        if (prop != null && !prop.trim().isEmpty()) return prop.trim();
        String env = System.getenv(key);
        if (env != null && !env.trim().isEmpty()) return env.trim();
        return defVal;
    }

    private static int parseInt(String raw, int defVal) {
        try {
            return Integer.parseInt(raw.trim());
        } catch (Exception e) {
            return defVal;
        }
    }

    /** Tạo tiền tố yyMMdd theo giờ Việt Nam (GMT+7) đúng chuẩn app_trans_id của ZaloPay */
    public static String todayYyMmDd() {
        return ZonedDateTime.now(VN_ZONE).format(YYMMDD_FMT);
    }

    /** Ký HMAC-SHA256 xuất chuỗi hex thường */
    public static String hmacSha256Hex(String key, String data) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] raw = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(raw.length * 2);
            for (byte b : raw) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi ký HMAC-SHA256 ZaloPay", e);
        }
    }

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

    /** mac = HMAC_SHA256(key1, app_id + "|" + app_trans_id + "|" + app_user + "|" + amount + "|" + app_time + "|" + embed_data + "|" + item) */
    public static String buildCreateMac(int appId, String appTransId, String appUser, long amount,
                                        long appTime, String embedData, String item) {
        String raw = appId + "|" + nonNull(appTransId) + "|" + nonNull(appUser) + "|"
                + amount + "|" + appTime + "|" + nonNull(embedData) + "|" + nonNull(item);
        return hmacSha256Hex(KEY1, raw);
    }

    /** mac = HMAC_SHA256(key1, app_id + "|" + app_trans_id + "|" + key1) */
    public static String buildQueryMac(int appId, String appTransId) {
        String raw = appId + "|" + nonNull(appTransId) + "|" + KEY1;
        return hmacSha256Hex(KEY1, raw);
    }

    /** Xác thực callback từ ZaloPay bằng key2 trên chuỗi data */
    public static boolean verifyCallbackMac(String dataJson, String receivedMac) {
        if (dataJson == null || dataJson.isEmpty() || receivedMac == null || receivedMac.isEmpty()) {
            return false;
        }
        String expected = hmacSha256Hex(KEY2, dataJson);
        return secureEquals(expected, receivedMac);
    }

    public static String escJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", " ")
                .replace("\r", " ")
                .replace("\t", " ");
    }

    public static String extractJsonString(String json, String key) {
        if (json == null || key == null) return "";
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"((?:[^\"\\\\]|\\\\.)*)\"");
        Matcher m = p.matcher(json);
        if (m.find()) {
            return unescapeJson(m.group(1));
        }
        return "";
    }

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