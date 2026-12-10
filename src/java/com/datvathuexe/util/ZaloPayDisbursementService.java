package com.datvathuexe.util;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.spec.X509EncodedKeySpec;
import java.time.Duration;
import java.util.Base64;
import javax.crypto.Cipher;

public class ZaloPayDisbursementService {

    private static final HttpClient HTTP = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private static final String BASE_SB = "https://sb-openapi.zalopay.vn";

    public static class DisbursementTestResult {
        public boolean ok;
        public int returnCode;
        public String message;
        public String rawBody;
    }

    /**
     * Mã hóa thông tin người nhận (bank_code, account_no...) bằng RSA Public Key của ZaloPay
     * khi bạn có cặp khóa Disbursement riêng từ ZaloPay Merchant Portal.
     */
    public static String encryptReceiverInfoRsa(String receiverJson, String base64PublicKey) throws Exception {
        byte[] keyBytes = Base64.getDecoder().decode(base64PublicKey.trim());
        PublicKey pubKey = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(keyBytes));
        Cipher cipher = Cipher.getInstance("RSA/ECB/PKCS1Padding");
        cipher.init(Cipher.ENCRYPT_MODE, pubKey);
        byte[] encrypted = cipher.doFinal(receiverJson.getBytes(StandardCharsets.UTF_8));
        return Base64.getEncoder().encodeToString(encrypted);
    }

    /**
     * Gọi thử API kiểm tra / chuyển tiền Disbursement trên ZaloPay Sandbox.
     * Nếu app_id 2554 công khai chưa bật quyền Disbursement, ZaloPay sẽ trả mã lỗi tương ứng để kiểm tra.
     */
    public static DisbursementTestResult testVerifyAccount(String bankCode, String accountNo) {
        DisbursementTestResult out = new DisbursementTestResult();
        long time = System.currentTimeMillis();
        String receiverJson = "{\"bank_code\":\"" + ZaloPayConfig.escJson(bankCode)
                + "\",\"account_no\":\"" + ZaloPayConfig.escJson(accountNo) + "\"}";

        String rawMac = ZaloPayConfig.APP_ID + "|BANK|" + receiverJson + "|" + time;
        String mac = ZaloPayConfig.hmacSha256Hex(ZaloPayConfig.KEY1, rawMac);

        String jsonBody = "{"
                + "\"app_id\":" + ZaloPayConfig.APP_ID + ","
                + "\"disbursement_type\":\"BANK\","
                + "\"receiver_info\":\"" + ZaloPayConfig.escJson(receiverJson) + "\","
                + "\"time\":" + time + ","
                + "\"mac\":\"" + mac + "\""
                + "}";

        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(BASE_SB + "/v2/disbursement/verify-account"))
                    .timeout(Duration.ofSeconds(12))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(jsonBody, StandardCharsets.UTF_8))
                    .build();

            HttpResponse<String> resp = HTTP.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            out.rawBody = resp.body() == null ? "" : resp.body();
            out.returnCode = ZaloPayConfig.extractJsonInt(out.rawBody, "return_code", -1);
            String msg = ZaloPayConfig.extractJsonString(out.rawBody, "return_message");
            out.message = msg.isEmpty() ? out.rawBody : msg;
            out.ok = (resp.statusCode() >= 200 && resp.statusCode() < 300 && out.returnCode == 1);
        } catch (Exception e) {
            out.ok = false;
            out.returnCode = -99;
            out.message = "Lỗi kết nối API Disbursement Sandbox: " + e.getMessage();
        }
        return out;
    }
}