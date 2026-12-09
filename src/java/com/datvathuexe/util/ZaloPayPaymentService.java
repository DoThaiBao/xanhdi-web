package com.datvathuexe.util;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;

public class ZaloPayPaymentService {

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .version(HttpClient.Version.HTTP_1_1)
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private static final String USER_AGENT =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36";

    public static class CreateResult {
        public boolean ok;
        public int returnCode;
        public String returnMessage;
        public int subReturnCode;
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
        String item = "[]";

        String safeRedirect = ZaloPayConfig.escJson(redirectUrl);
        String embedData = "{\"redirecturl\":\"" + safeRedirect
                + "\",\"preferred_payment_method\":[\"zalopay_wallet\",\"vietqr\",\"domestic_card\",\"international_card\"]}";

        String mac = ZaloPayConfig.buildCreateMac(
                ZaloPayConfig.APP_ID, appTransId, appUser, amount, appTime, embedData, item);

        String bodyJson = "{"
                + "\"app_id\":" + ZaloPayConfig.APP_ID + ","
                + "\"app_user\":\"" + ZaloPayConfig.escJson(appUser) + "\","
                + "\"app_time\":" + appTime + ","
                + "\"amount\":" + amount + ","
                + "\"app_trans_id\":\"" + ZaloPayConfig.escJson(appTransId) + "\","
                + "\"embed_data\":\"" + ZaloPayConfig.escJson(embedData) + "\","
                + "\"item\":\"" + ZaloPayConfig.escJson(item) + "\","
                + "\"description\":\"" + ZaloPayConfig.escJson(description) + "\","
                + "\"expire_duration_seconds\":300,"
                + "\"callback_url\":\"" + ZaloPayConfig.escJson(callbackUrl) + "\","
                + "\"mac\":\"" + mac + "\""
                + "}";

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(ZaloPayConfig.CREATE_ENDPOINT))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(bodyJson, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.returnCode    = ZaloPayConfig.extractJsonInt(respBody, "return_code", -1);
            out.returnMessage = ZaloPayConfig.extractJsonString(respBody, "return_message");
            out.subReturnCode = ZaloPayConfig.extractJsonInt(respBody, "sub_return_code", 0);
            out.orderUrl      = ZaloPayConfig.extractJsonString(respBody, "order_url");
            out.zpTransToken  = ZaloPayConfig.extractJsonString(respBody, "zp_trans_token");
            out.qrCode        = ZaloPayConfig.extractJsonString(respBody, "qr_code");

            out.ok = (resp.statusCode() >= 200 && resp.statusCode() < 300
                    && out.returnCode == 1 && !out.orderUrl.isEmpty());

            if (!out.ok) {
                System.err.println("[ZaloPay CREATE ERROR] HTTP " + resp.statusCode()
                        + " | returnCode=" + out.returnCode
                        + " | subReturnCode=" + out.subReturnCode
                        + " | Body: " + respBody);
                String baseMsg = out.returnMessage.isEmpty() ? "ZaloPay từ chối tạo đơn" : out.returnMessage;
                out.returnMessage = baseMsg + " (HTTP " + resp.statusCode() + ", return_code=" + out.returnCode + ")";
            }
        } catch (Exception e) {
            out.ok = false;
            out.returnCode = -99;
            out.returnMessage = "Không thể kết nối đến cổng thanh toán ZaloPay: " + e.getMessage();
            System.err.println("[ZaloPay CREATE EXC] " + e.getMessage());
        }
        return out;
    }

    public static QueryResult queryOrder(String appTransId) {
        QueryResult out = new QueryResult();
        String mac = ZaloPayConfig.buildQueryMac(ZaloPayConfig.APP_ID, appTransId);

        String bodyJson = "{"
                + "\"app_id\":" + ZaloPayConfig.APP_ID + ","
                + "\"app_trans_id\":\"" + ZaloPayConfig.escJson(appTransId) + "\","
                + "\"mac\":\"" + mac + "\""
                + "}";

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(ZaloPayConfig.QUERY_ENDPOINT))
                    .timeout(Duration.ofSeconds(12))
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(bodyJson, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.returnCode    = ZaloPayConfig.extractJsonInt(respBody, "return_code", -1);
            out.returnMessage = ZaloPayConfig.extractJsonString(respBody, "return_message");
            out.isProcessing  = "true".equalsIgnoreCase(ZaloPayConfig.extractJsonValue(respBody, "is_processing"));
            out.amount        = ZaloPayConfig.extractJsonLong(respBody, "amount", -1L);
            out.zpTransId     = ZaloPayConfig.extractJsonValue(respBody, "zp_trans_id");
            out.ok            = (resp.statusCode() >= 200 && resp.statusCode() < 300);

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
}