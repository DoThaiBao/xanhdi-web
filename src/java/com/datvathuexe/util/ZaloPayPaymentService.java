package com.datvathuexe.util;

import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.Map;

public class ZaloPayPaymentService {

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .version(HttpClient.Version.HTTP_1_1)
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private static final String USER_AGENT
            = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36";

    public static class CreateResult {

        public boolean ok;
        public int returnCode;
        public String returnMessage;
        public int subReturnCode;
        public String subReturnMessage;
        public String orderUrl;
        public String zpTransToken;
        public String qrCode;
    }

    public static class QueryResult {

        public boolean ok;
        public int returnCode;
        public String returnMessage;
        public boolean isProcessing;
        public long amount;
        public String zpTransId;
    }

    public static CreateResult createOrder(String appTransId, String appUser, long amount,
            String description, String callbackUrl, String redirectUrl) {
        CreateResult out = new CreateResult();
        long appTime = System.currentTimeMillis();
        String cleanUser = (appUser == null || appUser.trim().isEmpty()) ? "xanhdi_user" : appUser.trim();
        String item = "[]";
        String embedData = (redirectUrl != null && !redirectUrl.trim().isEmpty())
                ? "{\"redirecturl\":\"" + ZaloPayConfig.escJson(redirectUrl.trim()) + "\"}"
                : "{}";

        String mac = ZaloPayConfig.buildCreateMac(
                ZaloPayConfig.APP_ID, appTransId, cleanUser, amount, appTime, embedData, item);

        Map<String, String> params = new LinkedHashMap<>();
        params.put("app_id", String.valueOf(ZaloPayConfig.APP_ID));
        params.put("app_user", cleanUser);
        params.put("app_time", String.valueOf(appTime));
        params.put("amount", String.valueOf(amount));
        params.put("app_trans_id", appTransId);
        params.put("bank_code", "zalopayapp");
        params.put("embed_data", embedData);
        params.put("item", item);
        params.put("description", description != null ? description : "Thanh toan XanhDi");
        if (callbackUrl != null && !callbackUrl.trim().isEmpty()) {
            params.put("callback_url", callbackUrl.trim());
        }
        params.put("mac", mac);

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(ZaloPayConfig.CREATE_ENDPOINT))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/x-www-form-urlencoded;charset=UTF-8")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(encodeForm(params), StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.returnCode = ZaloPayConfig.extractJsonInt(respBody, "return_code", -1);
            out.returnMessage = ZaloPayConfig.extractJsonString(respBody, "return_message");
            out.subReturnCode = ZaloPayConfig.extractJsonInt(respBody, "sub_return_code", 0);
            out.subReturnMessage = ZaloPayConfig.extractJsonString(respBody, "sub_return_message");
            out.orderUrl = ZaloPayConfig.extractJsonString(respBody, "order_url");
            out.zpTransToken = ZaloPayConfig.extractJsonString(respBody, "zp_trans_token");
            out.qrCode = ZaloPayConfig.extractJsonString(respBody, "qr_code");

            out.ok = (resp.statusCode() >= 200 && resp.statusCode() < 300
                    && out.returnCode == 1 && !out.orderUrl.isEmpty());

            if (!out.ok) {
                String k1Prefix = ZaloPayConfig.KEY1.substring(0, Math.min(4, ZaloPayConfig.KEY1.length()));
                System.err.println("[ZaloPay CREATE ERROR] app_id=" + ZaloPayConfig.APP_ID
                        + " | key1=" + k1Prefix + "..."
                        + " | app_trans_id=" + appTransId
                        + " | amount=" + amount
                        + " | mac=" + mac
                        + " | Body: " + respBody);
                String detail = !out.subReturnMessage.isEmpty() ? out.subReturnMessage : out.returnMessage;
                if (detail.isEmpty()) {
                    detail = "ZaloPay từ chối tạo đơn (HTTP " + resp.statusCode() + ").";
                }
                out.returnMessage = detail + " [code=" + out.returnCode + "/" + out.subReturnCode
                        + " | app_id=" + ZaloPayConfig.APP_ID + " | key1=" + k1Prefix + "]";
            }
        } catch (Exception e) {
            out.ok = false;
            out.returnCode = -99;
            out.returnMessage = "Không thể kết nối cổng ZaloPay Sandbox: " + e.getMessage();
            System.err.println("[ZaloPay CREATE EXC] " + e.getMessage());
        }
        return out;
    }

    public static QueryResult queryOrder(String appTransId) {
        QueryResult out = new QueryResult();
        String mac = ZaloPayConfig.buildQueryMac(ZaloPayConfig.APP_ID, appTransId);

        Map<String, String> params = new LinkedHashMap<>();
        params.put("app_id", String.valueOf(ZaloPayConfig.APP_ID));
        params.put("app_trans_id", appTransId);
        params.put("mac", mac);

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(ZaloPayConfig.QUERY_ENDPOINT))
                    .timeout(Duration.ofSeconds(12))
                    .header("Content-Type", "application/x-www-form-urlencoded;charset=UTF-8")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(encodeForm(params), StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.returnCode = ZaloPayConfig.extractJsonInt(respBody, "return_code", -1);
            out.returnMessage = ZaloPayConfig.extractJsonString(respBody, "return_message");
            out.isProcessing = "true".equalsIgnoreCase(ZaloPayConfig.extractJsonValue(respBody, "is_processing"));
            out.amount = ZaloPayConfig.extractJsonLong(respBody, "amount", -1L);
            out.zpTransId = ZaloPayConfig.extractJsonValue(respBody, "zp_trans_id");
            out.ok = (resp.statusCode() >= 200 && resp.statusCode() < 300);

            if (!out.ok) {
                System.err.println("[ZaloPay QUERY ERROR] HTTP " + resp.statusCode() + " | Body: " + respBody);
            }
        } catch (Exception e) {
            out.ok = false;
            out.returnCode = -99;
            out.returnMessage = "Lỗi truy vấn trạng thái ZaloPay: " + e.getMessage();
        }
        return out;
    }

    private static String encodeForm(Map<String, String> params) {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> e : params.entrySet()) {
            if (sb.length() > 0) {
                sb.append('&');
            }
            sb.append(URLEncoder.encode(e.getKey(), StandardCharsets.UTF_8));
            sb.append('=');
            sb.append(URLEncoder.encode(e.getValue() != null ? e.getValue() : "", StandardCharsets.UTF_8));
        }
        return sb.toString();
    }
}
