package com.datvathuexe.util;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.UUID;

public class MoMoPaymentService {

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .version(HttpClient.Version.HTTP_1_1)
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private static final String USER_AGENT =
            "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36";

    // Đổi sang "payWithMethod" để MoMo hiện đủ: Ví MoMo, Thẻ ATM nội địa, Thẻ quốc tế
    // (Nếu muốn vào thẳng form nhập Thẻ ATM nội địa thì đổi thành "payWithATM")
    private static final String DEFAULT_REQUEST_TYPE = "payWithMethod";

    public static class CreateResult {
        public boolean ok;
        public int resultCode;
        public String message;
        public String payUrl;
        public String qrCodeUrl;
        public String deeplink;
    }

    public static class QueryResult {
        public boolean ok;
        public int resultCode;
        public String message;
        public long amount;
        public String transId;
        public String payType;
    }

    public static CreateResult createPayment(String orderId, String requestId, long amount,
                                             String orderInfo, String redirectUrl,
                                             String ipnUrl, String extraData) {
        return createPayment(orderId, requestId, amount, orderInfo, redirectUrl, ipnUrl, extraData, DEFAULT_REQUEST_TYPE);
    }

    public static CreateResult createPayment(String orderId, String requestId, long amount,
                                             String orderInfo, String redirectUrl,
                                             String ipnUrl, String extraData, String requestType) {
        CreateResult out = new CreateResult();
        String safeType = (requestType == null || requestType.isBlank()) ? DEFAULT_REQUEST_TYPE : requestType.trim();
        String safeExtra = extraData == null ? "" : extraData;

        String rawSig = MoMoConfig.buildCreateRawSignature(
                amount, safeExtra, ipnUrl, orderId, orderInfo, redirectUrl, requestId, safeType);
        String signature = MoMoConfig.signHmacSha256(rawSig);

        String bodyJson = "{"
                + "\"partnerCode\":\"" + MoMoConfig.escJson(MoMoConfig.PARTNER_CODE) + "\","
                + "\"partnerName\":\"XanhDi\","
                + "\"storeId\":\"XanhDiWeb\","
                + "\"requestId\":\"" + MoMoConfig.escJson(requestId) + "\","
                + "\"amount\":" + amount + ","
                + "\"orderId\":\"" + MoMoConfig.escJson(orderId) + "\","
                + "\"orderInfo\":\"" + MoMoConfig.escJson(orderInfo) + "\","
                + "\"redirectUrl\":\"" + MoMoConfig.escJson(redirectUrl) + "\","
                + "\"ipnUrl\":\"" + MoMoConfig.escJson(ipnUrl) + "\","
                + "\"lang\":\"vi\","
                + "\"requestType\":\"" + MoMoConfig.escJson(safeType) + "\","
                + "\"autoCapture\":true,"
                + "\"extraData\":\"" + MoMoConfig.escJson(safeExtra) + "\","
                + "\"signature\":\"" + signature + "\""
                + "}";

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(MoMoConfig.CREATE_ENDPOINT))
                    .timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(bodyJson, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.resultCode = MoMoConfig.extractJsonInt(respBody, "resultCode", -1);
            out.message    = MoMoConfig.extractJsonString(respBody, "message");
            out.payUrl     = MoMoConfig.extractJsonString(respBody, "payUrl");
            out.qrCodeUrl  = MoMoConfig.extractJsonString(respBody, "qrCodeUrl");
            out.deeplink   = MoMoConfig.extractJsonString(respBody, "deeplink");
            out.ok = (resp.statusCode() >= 200 && resp.statusCode() < 300 && out.resultCode == 0
                    && (!out.payUrl.isEmpty() || !out.qrCodeUrl.isEmpty()));

            if (!out.ok) {
                System.err.println("[MoMo CREATE ERROR] HTTP " + resp.statusCode() + " | Body: " + respBody);
                if (out.message.isEmpty()) {
                    String preview = respBody.replaceAll("<[^>]*>", " ").replaceAll("\\s+", " ").trim();
                    if (preview.length() > 160) preview = preview.substring(0, 160) + "...";
                    out.message = "MoMo API HTTP " + resp.statusCode()
                            + (preview.isEmpty() ? " (không có nội dung phản hồi)." : " | " + preview);
                }
            }
        } catch (Exception e) {
            out.ok = false;
            out.resultCode = -99;
            out.message = "Không thể kết nối đến máy chủ MoMo Developer API: " + e.getMessage();
        }
        return out;
    }

    public static QueryResult queryStatus(String orderId) {
        QueryResult out = new QueryResult();
        String queryRequestId = "QRY_" + UUID.randomUUID().toString().replace("-", "").substring(0, 14).toUpperCase();

        String rawSig = MoMoConfig.buildQueryRawSignature(orderId, queryRequestId);
        String signature = MoMoConfig.signHmacSha256(rawSig);

        String bodyJson = "{"
                + "\"partnerCode\":\"" + MoMoConfig.escJson(MoMoConfig.PARTNER_CODE) + "\","
                + "\"requestId\":\"" + queryRequestId + "\","
                + "\"orderId\":\"" + MoMoConfig.escJson(orderId) + "\","
                + "\"lang\":\"vi\","
                + "\"signature\":\"" + signature + "\""
                + "}";

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(MoMoConfig.QUERY_ENDPOINT))
                    .timeout(Duration.ofSeconds(12))
                    .header("Content-Type", "application/json")
                    .header("Accept", "application/json")
                    .header("User-Agent", USER_AGENT)
                    .POST(HttpRequest.BodyPublishers.ofString(bodyJson, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            String respBody = resp.body() == null ? "" : resp.body();

            out.resultCode = MoMoConfig.extractJsonInt(respBody, "resultCode", -1);
            out.message    = MoMoConfig.extractJsonString(respBody, "message");
            out.amount     = MoMoConfig.extractJsonLong(respBody, "amount", -1L);
            out.transId    = MoMoConfig.extractJsonValue(respBody, "transId");
            out.payType    = MoMoConfig.extractJsonString(respBody, "payType");
            out.ok         = (resp.statusCode() >= 200 && resp.statusCode() < 300);

            if (!out.ok) {
                System.err.println("[MoMo QUERY ERROR] HTTP " + resp.statusCode() + " | Body: " + respBody);
            }
        } catch (Exception e) {
            out.ok = false;
            out.resultCode = -99;
            out.message = "Lỗi truy vấn trạng thái MoMo: " + e.getMessage();
        }
        return out;
    }
}