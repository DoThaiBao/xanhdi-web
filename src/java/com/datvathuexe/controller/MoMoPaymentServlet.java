package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.MoMoConfig;
import com.datvathuexe.util.MoMoPaymentService;
import com.datvathuexe.util.MoMoStore;
import com.datvathuexe.util.MoMoStore.MoMoTx;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Map;
import java.util.UUID;

@WebServlet(
    name = "MoMoPaymentServlet",
    urlPatterns = {
        "/api/momo/create",
        "/api/momo/ipn",
        "/api/momo/status",
        "/api/momo/finalize",
        "/api/momo/return"
    }
)
public class MoMoPaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        if ("/api/momo/status".equals(path)) {
            handleStatus(request, response);
            return;
        }
        if ("/api/momo/return".equals(path)) {
            handleReturnPage(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        switch (path) {
            case "/api/momo/create":
                handleCreate(request, response);
                break;
            case "/api/momo/ipn":
                handleIpnWebhook(request, response);
                break;
            case "/api/momo/finalize":
                handleFinalize(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        if (!DBConnection.isDatabaseReachable()) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(DBConnection.DB_OFFLINE_MSG) + "\"}");
            return;
        }

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.\"}");
            return;
        }

        String bizType = safeTrim(request.getParameter("type")).toUpperCase();
        MoMoTx tx = new MoMoTx();
        tx.userId = user.getId();
        tx.bizType = bizType;
        String serviceLabel = "Thanh toán XanhDi";

        if ("TOPUP".equals(bizType)) {
            long amount = parseLong(request.getParameter("amount"));
            if (amount < 50_000L || amount > MoMoConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền nạp qua MoMo phải từ 50.000đ đến 50.000.000đ.\"}");
                return;
            }
            tx.amount = amount;
            tx.orderInfo = "Nap vi XanhDi - " + user.getPhone();
            tx.returnTo = safeTrim(request.getParameter("returnTo"));
            serviceLabel = "Nạp Ví XanhDi";

        } else if ("CHECKOUT".equals(bizType)) {
            @SuppressWarnings("unchecked")
            Map<String, Object> draft = (Map<String, Object>) session.getAttribute("PENDING_CHECKOUT");
            if (draft == null || draft.get("carId") == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Không tìm thấy đơn đặt xe nháp. Vui lòng đặt lại.\"}");
                return;
            }
            Car car = CarStore.findById((Integer) draft.get("carId"));
            if (car == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Xe không tồn tại hoặc đã ngừng cho thuê.\"}");
                return;
            }

            LocalDateTime start = (LocalDateTime) draft.get("start");
            LocalDateTime end = (LocalDateTime) draft.get("end");
            if (start == null || end == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Thiếu thời gian nhận/trả xe.\"}");
                return;
            }
            if (RentalStore.hasScheduleConflict(car.getId(), start, end)) {
                writeJson(response, "{\"ok\":false,\"message\":\"Khung giờ này vừa có khách hàng khác đặt trước. Vui lòng chọn khung giờ khác.\"}");
                return;
            }

            String paymentPlan = "FULL".equals(draft.get("paymentPlan")) ? "FULL" : "DEPOSIT";
            String deliveryMode = "HOME_DELIVERY".equals(draft.get("deliveryMode")) ? "HOME_DELIVERY" : "SELF_PICKUP";
            String deliveryAddress = draft.get("deliveryAddress") != null ? String.valueOf(draft.get("deliveryAddress")) : "";
            boolean includeInsurance = Boolean.TRUE.equals(draft.get("includeInsurance"));
            int kmEstimate = (draft.get("kmEstimate") instanceof Number) ? ((Number) draft.get("kmEstimate")).intValue() : 0;
            String voucherCode = safeTrim(request.getParameter("voucherCode")).toUpperCase();

            RentalStore.PriceBreakdown pb = RentalStore.calculatePrice(
                    car, start, end, includeInsurance, "HOME_DELIVERY".equals(deliveryMode), kmEstimate);

            VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                    voucherCode, "BANK", pb.baseAmount, pb.discountAmount, pb.totalAmount);
            if (!vr.valid) {
                writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(vr.message) + "\"}");
                return;
            }

            long grossBeforeVoucher = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
            long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
            long safeVoucher = Math.max(0L, Math.min(vr.discountAmount, Math.min(maxPromo, grossBeforeVoucher)));
            long finalTotal = Math.max(0L, grossBeforeVoucher - safeVoucher);
            long payNow = "FULL".equals(paymentPlan) ? finalTotal : Math.round(finalTotal * 0.30);

            if (payNow < MoMoConfig.MIN_AMOUNT || payNow > MoMoConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền thanh toán qua MoMo phải từ 1.000đ đến 50.000.000đ.\"}");
                return;
            }

            tx.amount = payNow;
            tx.orderInfo = ("FULL".equals(paymentPlan) ? "Thanh toan 100% " : "Dat coc 30% ")
                    + car.getLicensePlate() + " - XanhDi";
            tx.carId = car.getId();
            tx.startTime = start;
            tx.endTime = end;
            tx.paymentPlan = paymentPlan;
            tx.deliveryMode = deliveryMode;
            tx.deliveryAddress = deliveryAddress;
            tx.voucherCode = safeVoucher > 0 ? voucherCode : null;
            tx.voucherDiscount = safeVoucher;
            serviceLabel = "Thuê xe tự lái";

        } else if ("RIDE".equals(bizType)) {
            int driverId = (int) parseLong(request.getParameter("driverId"));
            DriverProfile driver = DriverStore.findById(driverId);
            if (driver == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Không tìm thấy thông tin tài xế.\"}");
                return;
            }
            if (user.getId() == driver.getId()) {
                writeJson(response, "{\"ok\":false,\"message\":\"Bạn không thể tự đặt chuyến xe của chính tài khoản này.\"}");
                return;
            }

            String tripType = safeTrim(request.getParameter("tripType"));
            if (!"ROUND_TRIP".equals(tripType) && !"AIRPORT".equals(tripType)) tripType = "ONE_WAY";

            String pickupAddress = safeTrim(request.getParameter("pickupAddress"));
            String dropoffAddress = safeTrim(request.getParameter("dropoffAddress"));
            String note = safeTrim(request.getParameter("note"));
            int distanceKm = Math.max(2, (int) parseLong(request.getParameter("distanceKm")));

            LocalDateTime pickupTime;
            try {
                pickupTime = LocalDateTime.parse(safeTrim(request.getParameter("pickupTime")));
            } catch (Exception e) {
                writeJson(response, "{\"ok\":false,\"message\":\"Thời gian đón không hợp lệ.\"}");
                return;
            }

            if (pickupAddress.isEmpty() || dropoffAddress.isEmpty()) {
                writeJson(response, "{\"ok\":false,\"message\":\"Vui lòng nhập đầy đủ điểm đón và điểm đến.\"}");
                return;
            }
            if (pickupTime.isBefore(LocalDateTime.now().plusMinutes(30))) {
                writeJson(response, "{\"ok\":false,\"message\":\"Thời gian đón cần cách hiện tại tối thiểu 30 phút.\"}");
                return;
            }

            RideStore.FeasibilityResult feas = RideStore.checkFeasibility(driver.getId(), tripType, distanceKm, pickupTime);
            if (!feas.isFeasible()) {
                writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(feas.getReason()) + "\"}");
                return;
            }

            String voucherCode = safeTrim(request.getParameter("voucherCode")).toUpperCase();
            RideStore.FareBreakdown fb = RideStore.calculateFare(tripType, driver.getVehicleClass(), distanceKm);
            long voucherDiscount = 0L;
            if (!voucherCode.isEmpty()) {
                VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                        voucherCode, "BANK", fb.baseFare, fb.evDiscount, fb.subtotalBeforeVoucher);
                if (!vr.valid) {
                    writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(vr.message) + "\"}");
                    return;
                }
                voucherDiscount = vr.discountAmount;
            }

            long finalFare = Math.max(0L, fb.subtotalBeforeVoucher - voucherDiscount);
            if (finalFare < MoMoConfig.MIN_AMOUNT || finalFare > MoMoConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Cước chuyến thanh toán qua MoMo phải từ 1.000đ đến 50.000.000đ.\"}");
                return;
            }

            tx.amount = finalFare;
            tx.orderInfo = "Dat xe co tai xe " + driver.getShortName() + " (" + distanceKm + "km) - XanhDi";
            tx.driverId = driver.getId();
            tx.tripType = tripType;
            tx.pickupAddress = pickupAddress;
            tx.dropoffAddress = dropoffAddress;
            tx.distanceKm = distanceKm;
            tx.startTime = pickupTime;
            tx.rideNote = note;
            tx.voucherCode = voucherDiscount > 0 ? voucherCode : null;
            tx.voucherDiscount = voucherDiscount;
            serviceLabel = "Đặt xe có tài xế";

        } else {
            writeJson(response, "{\"ok\":false,\"message\":\"Loại giao dịch không hợp lệ.\"}");
            return;
        }

        String uniq = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 6).toUpperCase();
        tx.momoOrderId = "XD_MOMO_" + uniq;
        tx.momoRequestId = "REQ_" + uniq;

        String baseUrl = buildBaseUrl(request);
        String redirectUrl = baseUrl + "/api/momo/return";
        boolean isLocal = baseUrl.contains("localhost") || baseUrl.contains("127.0.0.1");
        String ipnUrl = isLocal ? "https://xanhdi.io.vn/api/momo/ipn" : (baseUrl + "/api/momo/ipn");

        MoMoPaymentService.CreateResult res = MoMoPaymentService.createPayment(
                tx.momoOrderId, tx.momoRequestId, tx.amount, tx.orderInfo, redirectUrl, ipnUrl, "");

        if (!res.ok) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(res.message) + "\"}");
            return;
        }

        tx.payUrl = res.payUrl;
        tx.qrCodeUrl = res.qrCodeUrl;

        if (!MoMoStore.insertPending(tx)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể khởi tạo phiên thanh toán lúc này. Vui lòng thử lại.\"}");
            return;
        }

        String qrData = (tx.qrCodeUrl != null && !tx.qrCodeUrl.isEmpty()) ? tx.qrCodeUrl : tx.payUrl;
        String qrImgUrl = "https://api.qrserver.com/v1/create-qr-code/?size=230x230&data="
                + URLEncoder.encode(qrData, StandardCharsets.UTF_8);

        String json = "{"
                + "\"ok\":true,"
                + "\"bizType\":\"" + MoMoConfig.escJson(tx.bizType) + "\","
                + "\"serviceLabel\":\"" + MoMoConfig.escJson(serviceLabel) + "\","
                + "\"orderId\":\"" + MoMoConfig.escJson(tx.momoOrderId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"orderInfo\":\"" + MoMoConfig.escJson(tx.orderInfo) + "\","
                + "\"payUrl\":\"" + MoMoConfig.escJson(tx.payUrl) + "\","
                + "\"qrCodeUrl\":\"" + MoMoConfig.escJson(tx.qrCodeUrl) + "\","
                + "\"qrImgUrl\":\"" + MoMoConfig.escJson(qrImgUrl) + "\","
                + "\"expiresIn\":300"
                + "}";
        writeJson(response, json);
    }

    private void handleIpnWebhook(HttpServletRequest request, HttpServletResponse response) throws IOException {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = request.getReader()) {
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
        }
        String body = sb.toString();

        String partnerCode  = MoMoConfig.extractJsonString(body, "partnerCode");
        String orderId      = MoMoConfig.extractJsonString(body, "orderId");
        String requestId    = MoMoConfig.extractJsonString(body, "requestId");
        String amountStr    = MoMoConfig.extractJsonValue(body, "amount");
        String orderInfo    = MoMoConfig.extractJsonString(body, "orderInfo");
        String orderType    = MoMoConfig.extractJsonString(body, "orderType");
        String transId      = MoMoConfig.extractJsonValue(body, "transId");
        String resultCode   = MoMoConfig.extractJsonValue(body, "resultCode");
        String message      = MoMoConfig.extractJsonString(body, "message");
        String payType      = MoMoConfig.extractJsonString(body, "payType");
        String responseTime = MoMoConfig.extractJsonValue(body, "responseTime");
        String extraData    = MoMoConfig.extractJsonString(body, "extraData");
        String signature    = MoMoConfig.extractJsonString(body, "signature");

        String rawSig = MoMoConfig.buildIpnRawSignature(
                amountStr, extraData, message, orderId, orderInfo, orderType,
                partnerCode, payType, requestId, responseTime, resultCode, transId);
        String expectedSig = MoMoConfig.signHmacSha256(rawSig);

        if (!MoMoConfig.PARTNER_CODE.equals(partnerCode) || !MoMoConfig.secureEquals(expectedSig, signature)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        MoMoTx tx = MoMoStore.findByOrderId(orderId);
        if (tx == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        long ipnAmount = parseLong(amountStr);
        int rc = (int) parseLong(resultCode);

        if (ipnAmount != tx.amount) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        if (rc == 0) {
            MoMoStore.markVerifiedPaid(orderId, transId, rc, message);
        } else if (rc != 1000 && rc != 7000 && rc != 7002) {
            String st = (rc == 1005) ? "EXPIRED" : "FAILED";
            MoMoStore.markFailedOrExpired(orderId, st, rc, message);
        }

        response.setStatus(HttpServletResponse.SC_NO_CONTENT);
    }

    private void handleStatus(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"status\":\"UNAUTHORIZED\",\"message\":\"Vui lòng đăng nhập.\"}");
            return;
        }

        String orderId = safeTrim(request.getParameter("orderId"));
        MoMoTx tx = MoMoStore.findByOrderId(orderId);
        if (tx == null || tx.userId != user.getId()) {
            writeJson(response, "{\"ok\":false,\"status\":\"NOT_FOUND\",\"message\":\"Không tìm thấy phiên giao dịch hợp lệ.\"}");
            return;
        }

        if ("PENDING".equals(tx.status)) {
            if (tx.createdAt != null && Duration.between(tx.createdAt, LocalDateTime.now()).toMinutes() >= 10) {
                MoMoStore.markFailedOrExpired(orderId, "EXPIRED", 1005, "Mã QR thanh toán đã hết hạn.");
                tx.status = "EXPIRED";
                tx.resultMessage = "Mã QR thanh toán đã hết hạn. Vui lòng tạo mã mới.";
            } else {
                MoMoPaymentService.QueryResult qr = MoMoPaymentService.queryStatus(orderId);
                if (qr.ok) {
                    if (qr.resultCode == 0 && qr.amount == tx.amount) {
                        MoMoStore.markVerifiedPaid(orderId, qr.transId, qr.resultCode, qr.message);
                        tx.status = "VERIFIED_PAID";
                        tx.momoTransId = qr.transId;
                        tx.resultMessage = "Đã nhận thanh toán thành công từ MoMo.";
                    } else if (qr.resultCode == 1005) {
                        MoMoStore.markFailedOrExpired(orderId, "EXPIRED", qr.resultCode, qr.message);
                        tx.status = "EXPIRED";
                        tx.resultMessage = "Giao dịch thanh toán đã hết hạn.";
                    } else if (qr.resultCode == 1006 || qr.resultCode == 1001 || qr.resultCode == 1003) {
                        MoMoStore.markFailedOrExpired(orderId, "FAILED", qr.resultCode, qr.message);
                        tx.status = "FAILED";
                        tx.resultMessage = !qr.message.isEmpty() ? qr.message : "Giao dịch bị hủy hoặc số dư không đủ.";
                    }
                }
            }
        }

        String json = "{"
                + "\"ok\":true,"
                + "\"status\":\"" + MoMoConfig.escJson(tx.status) + "\","
                + "\"momoTransId\":\"" + MoMoConfig.escJson(tx.momoTransId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"redirectUrl\":\"" + MoMoConfig.escJson(tx.redirectUrl) + "\","
                + "\"message\":\"" + MoMoConfig.escJson(tx.resultMessage) + "\""
                + "}";
        writeJson(response, json);
    }

    private void handleFinalize(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        if (!DBConnection.isDatabaseReachable()) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + MoMoConfig.escJson(DBConnection.DB_OFFLINE_MSG) + "\"}");
            return;
        }

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn.\"}");
            return;
        }

        String orderId = safeTrim(request.getParameter("orderId"));
        MoMoTx tx = MoMoStore.findByOrderId(orderId);
        if (tx == null || tx.userId != user.getId()) {
            writeJson(response, "{\"ok\":false,\"message\":\"Giao dịch không tồn tại hoặc không thuộc tài khoản của bạn.\"}");
            return;
        }

        if ("COMPLETED".equals(tx.status)) {
            writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + MoMoConfig.escJson(tx.redirectUrl) + "\",\"message\":\"Giao dịch đã được hoàn tất.\"}");
            return;
        }

        if (!"VERIFIED_PAID".equals(tx.status)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Giao dịch chưa được xác nhận thanh toán thành công.\"}");
            return;
        }

        // Xác thực đối soát lại lần 2 trực tiếp với máy chủ MoMo
        MoMoPaymentService.QueryResult verifyAgain = MoMoPaymentService.queryStatus(orderId);
        if (!verifyAgain.ok || verifyAgain.resultCode != 0 || verifyAgain.amount != tx.amount) {
            writeJson(response, "{\"ok\":false,\"message\":\"Đối soát giao dịch chưa khớp (mã " + verifyAgain.resultCode + "). Vui lòng thử lại.\"}");
            return;
        }

        if (!MoMoStore.claimForFinalization(orderId, user.getId())) {
            MoMoTx refreshed = MoMoStore.findByOrderId(orderId);
            if (refreshed != null && "COMPLETED".equals(refreshed.status)) {
                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + MoMoConfig.escJson(refreshed.redirectUrl) + "\"}");
                return;
            }
            writeJson(response, "{\"ok\":false,\"message\":\"Hệ thống đang xử lý giao dịch, vui lòng đợi vài giây.\"}");
            return;
        }

        String ctx = request.getContextPath();
        try {
            if ("TOPUP".equals(tx.bizType)) {
                boolean ok = WalletStore.topUp(user.getId(), tx.amount,
                        "Nạp tiền qua MoMo (Mã GD: " + tx.momoTransId + ")");
                if (!ok) throw new IllegalStateException("Không thể cộng số dư vào ví.");

                String redirect = "checkout".equals(tx.returnTo)
                        ? (ctx + "/rental/checkout?topup=1")
                        : (ctx + "/wallet?msg=topup_ok");
                MoMoStore.markCompleted(orderId, "WALLET_TOPUP_" + tx.momoTransId, redirect);

                NotificationStore.push(
                        user.getId(),
                        "Nạp tiền thành công",
                        "Đã cộng +" + String.format("%,d", tx.amount) + "đ vào Ví XanhDi (Mã GD MoMo: " + tx.momoTransId + ").",
                        "/wallet"
                );
                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + MoMoConfig.escJson(redirect) + "\",\"message\":\"Nạp tiền vào ví thành công!\"}");
                return;
            }

            if ("CHECKOUT".equals(tx.bizType)) {
                Car car = tx.carId != null ? CarStore.findById(tx.carId) : null;
                if (car == null) throw new IllegalStateException("Không tìm thấy xe để tạo đơn.");

                String idNumber = (user.getIdNumber() != null && !user.getIdNumber().trim().isEmpty())
                        ? user.getIdNumber().trim() : "Đã xác thực";
                String licenseNo = (user.getLicenseNumber() != null && !user.getLicenseNumber().trim().isEmpty())
                        ? user.getLicenseNumber().trim() : "Đã xác thực";

                RentalOrder order = RentalStore.createOrder(user, car, tx.startTime, tx.endTime,
                        tx.deliveryMode, tx.deliveryAddress != null ? tx.deliveryAddress : "",
                        tx.paymentPlan, idNumber, licenseNo,
                        "BANK", tx.voucherCode, tx.voucherDiscount);

                if (order == null) throw new IllegalStateException("Không thể lưu đơn thuê xe.");

                session.removeAttribute("PENDING_CHECKOUT");

                Invoice latestInv = (order.getInvoices() != null && !order.getInvoices().isEmpty())
                        ? order.getInvoices().get(order.getInvoices().size() - 1) : null;
                String invUrl = (latestInv != null)
                        ? ("/invoice?code=" + latestInv.getInvoiceCode())
                        : "/customer/rentals";
                String fullRedirect = ctx + invUrl + (latestInv != null ? "&created=1" : "");

                MoMoStore.markCompleted(orderId, order.getOrderCode(), fullRedirect);

                NotificationStore.push(
                        user.getId(),
                        "Thanh toán thành công đơn #" + order.getOrderCode(),
                        "Đã thanh toán " + String.format("%,d", tx.amount) + "đ qua MoMo (Mã GD: " + tx.momoTransId + ").",
                        invUrl
                );
                NotificationStore.push(
                        car.getOwnerId(),
                        "Đơn thuê mới đã thanh toán #" + order.getOrderCode(),
                        "Khách " + user.getFullName() + " vừa đặt " + car.getName() + " (" + order.getPaymentPlanLabel() + ").",
                        "/owner/dashboard"
                );

                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + MoMoConfig.escJson(fullRedirect) + "\",\"message\":\"Hoàn tất thanh toán đơn #" + order.getOrderCode() + "!\"}");
                return;
            }

            if ("RIDE".equals(tx.bizType)) {
                DriverProfile driver = tx.driverId != null ? DriverStore.findById(tx.driverId) : null;
                if (driver == null) throw new IllegalStateException("Không tìm thấy thông tin tài xế.");

                RideStore.createDirectRide(
                        user, driver,
                        tx.tripType != null ? tx.tripType : "ONE_WAY",
                        tx.pickupAddress != null ? tx.pickupAddress : "",
                        tx.dropoffAddress != null ? tx.dropoffAddress : "",
                        tx.distanceKm != null ? tx.distanceKm : 15,
                        tx.startTime != null ? tx.startTime : LocalDateTime.now().plusHours(1),
                        "BANK",
                        tx.voucherCode,
                        tx.voucherDiscount,
                        tx.rideNote != null ? tx.rideNote : ""
                );

                String fullRedirect = ctx + "/customer/rides?created=1";
                MoMoStore.markCompleted(orderId, "RIDE_" + tx.momoTransId, fullRedirect);

                NotificationStore.push(
                        user.getId(),
                        "Thanh toán chuyến xe thành công",
                        "Đã thanh toán " + String.format("%,d", tx.amount) + "đ qua MoMo cho chuyến cùng tài xế "
                                + driver.getShortName() + " (Mã GD: " + tx.momoTransId + ").",
                        "/customer/rides"
                );

                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + MoMoConfig.escJson(fullRedirect) + "\",\"message\":\"Đặt xe có tài xế thành công!\"}");
                return;
            }

            MoMoStore.revertClaimToVerified(orderId);
            writeJson(response, "{\"ok\":false,\"message\":\"Loại giao dịch không được hỗ trợ.\"}");
        } catch (Exception e) {
            MoMoStore.revertClaimToVerified(orderId);
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể hoàn tất đơn hàng: " + MoMoConfig.escJson(e.getMessage()) + "\"}");
        }
    }

    private void handleReturnPage(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        String orderId = safeTrim(request.getParameter("orderId"));
        String resultCode = safeTrim(request.getParameter("resultCode"));
        String transId = safeTrim(request.getParameter("transId"));
        String message = safeTrim(request.getParameter("message"));
        String amountStr = safeTrim(request.getParameter("amount"));
        String partnerCode = safeTrim(request.getParameter("partnerCode"));
        String signature = safeTrim(request.getParameter("signature"));

        if (!orderId.isEmpty() && !signature.isEmpty()) {
            String rawSig = MoMoConfig.buildIpnRawSignature(
                    amountStr,
                    safeTrim(request.getParameter("extraData")),
                    message,
                    orderId,
                    safeTrim(request.getParameter("orderInfo")),
                    safeTrim(request.getParameter("orderType")),
                    partnerCode,
                    safeTrim(request.getParameter("payType")),
                    safeTrim(request.getParameter("requestId")),
                    safeTrim(request.getParameter("responseTime")),
                    resultCode,
                    transId
            );
            if (MoMoConfig.PARTNER_CODE.equals(partnerCode)
                    && MoMoConfig.secureEquals(MoMoConfig.signHmacSha256(rawSig), signature)) {
                MoMoTx tx = MoMoStore.findByOrderId(orderId);
                if (tx != null && tx.amount == parseLong(amountStr) && "0".equals(resultCode)) {
                    MoMoStore.markVerifiedPaid(orderId, transId, 0, message);
                }
            }
        }

        boolean ok = "0".equals(resultCode);
        response.getWriter().write("<!DOCTYPE html><html lang='vi'><head><meta charset='UTF-8'>"
                + "<meta name='viewport' content='width=device-width,initial-scale=1'>"
                + "<title>Kết quả thanh toán MoMo - XanhDi</title>"
                + "<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'></head>"
                + "<body class='bg-light d-flex align-items-center justify-content-center min-vh-100 p-3'>"
                + "<div class='bg-white rounded-4 shadow-sm p-4 text-center' style='max-width:420px;width:100%;'>"
                + (ok
                    ? "<h4 class='fw-bold text-success mb-2'>Thanh toán MoMo thành công</h4>"
                      + "<p class='small text-secondary mb-3'>Mã giao dịch: <strong>" + escHtml(transId) + "</strong>.<br>"
                      + "Vui lòng quay lại trang <strong>XanhDi</strong> để bấm <strong>Xác nhận hoàn tất</strong>.</p>"
                    : "<h4 class='fw-bold text-danger mb-2'>Giao dịch chưa hoàn tất</h4>"
                      + "<p class='small text-secondary mb-3'>" + escHtml(message.isEmpty() ? "Giao dịch đã bị hủy hoặc không thành công." : message) + "</p>")
                + "<button type='button' onclick='window.close()' class='btn btn-success w-100'>Đóng cửa sổ</button>"
                + "</div></body></html>");
    }

    private String buildBaseUrl(HttpServletRequest req) {
        if (!MoMoConfig.PUBLIC_BASE_URL.isEmpty()) {
            String base = MoMoConfig.PUBLIC_BASE_URL;
            return base.endsWith("/") ? base.substring(0, base.length() - 1) : base;
        }
        String proto = req.getHeader("X-Forwarded-Proto");
        String scheme = (proto != null && !proto.isEmpty()) ? proto : req.getScheme();
        String host = req.getServerName();
        int port = req.getServerPort();
        boolean def = ("http".equalsIgnoreCase(scheme) && port == 80) || ("https".equalsIgnoreCase(scheme) && port == 443);
        return scheme + "://" + host + (def ? "" : ":" + port) + req.getContextPath();
    }

    private void writeJson(HttpServletResponse resp, String json) throws IOException {
        resp.getWriter().write(json);
    }

    private long parseLong(String s) {
        try { return Long.parseLong(s.trim()); } catch (Exception e) { return 0L; }
    }

    private String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }

    private String escHtml(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}