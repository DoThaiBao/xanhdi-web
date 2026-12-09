package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import com.datvathuexe.util.ZaloPayConfig;
import com.datvathuexe.util.ZaloPayPaymentService;
import com.datvathuexe.util.ZaloPayStore;
import com.datvathuexe.util.ZaloPayStore.ZaloPayTx;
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
    name = "ZaloPayPaymentServlet",
    urlPatterns = {
        "/api/zalopay/create",
        "/api/zalopay/callback",
        "/api/zalopay/status",
        "/api/zalopay/finalize",
        "/api/zalopay/return"
    }
)
public class ZaloPayPaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        if ("/api/zalopay/status".equals(path)) {
            handleStatus(request, response);
            return;
        }
        if ("/api/zalopay/return".equals(path)) {
            handleReturnPage(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        switch (path) {
            case "/api/zalopay/create":
                handleCreate(request, response);
                break;
            case "/api/zalopay/callback":
                handleCallback(request, response);
                break;
            case "/api/zalopay/finalize":
                handleFinalize(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        if (!DBConnection.isDatabaseReachable()) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(DBConnection.DB_OFFLINE_MSG) + "\"}");
            return;
        }

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.\"}");
            return;
        }

        String bizType = safeTrim(request.getParameter("type")).toUpperCase();
        ZaloPayTx tx = new ZaloPayTx();
        tx.userId = user.getId();
        tx.bizType = bizType;
        String serviceLabel = "Thanh toán XanhDi";

        if ("TOPUP".equals(bizType)) {
            long amount = parseLong(request.getParameter("amount"));
            if (amount < 50_000L || amount > ZaloPayConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền nạp qua ZaloPay phải từ 50.000đ đến 50.000.000đ.\"}");
                return;
            }
            tx.amount = amount;
            tx.description = "Nap vi XanhDi - " + user.getPhone();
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
                writeJson(response, "{\"ok\":false,\"message\":\"Khung giờ này vừa có khách hàng khác đặt trước.\"}");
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
                writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(vr.message) + "\"}");
                return;
            }

            long grossBeforeVoucher = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
            long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
            long safeVoucher = Math.max(0L, Math.min(vr.discountAmount, Math.min(maxPromo, grossBeforeVoucher)));
            long finalTotal = Math.max(0L, grossBeforeVoucher - safeVoucher);
            long payNow = "FULL".equals(paymentPlan) ? finalTotal : Math.round(finalTotal * 0.30);

            if (payNow < ZaloPayConfig.MIN_AMOUNT || payNow > ZaloPayConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền thanh toán qua ZaloPay phải từ 1.000đ đến 50.000.000đ.\"}");
                return;
            }

            tx.amount = payNow;
            tx.description = ("FULL".equals(paymentPlan) ? "Thanh toan 100% " : "Dat coc 30% ")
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
                writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(feas.getReason()) + "\"}");
                return;
            }

            String voucherCode = safeTrim(request.getParameter("voucherCode")).toUpperCase();
            RideStore.FareBreakdown fb = RideStore.calculateFare(tripType, driver.getVehicleClass(), distanceKm);
            long voucherDiscount = 0L;
            if (!voucherCode.isEmpty()) {
                VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                        voucherCode, "BANK", fb.baseFare, fb.evDiscount, fb.subtotalBeforeVoucher);
                if (!vr.valid) {
                    writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(vr.message) + "\"}");
                    return;
                }
                voucherDiscount = vr.discountAmount;
            }

            long finalFare = Math.max(0L, fb.subtotalBeforeVoucher - voucherDiscount);
            if (finalFare < ZaloPayConfig.MIN_AMOUNT || finalFare > ZaloPayConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Cước chuyến thanh toán qua ZaloPay phải từ 1.000đ đến 50.000.000đ.\"}");
                return;
            }

            tx.amount = finalFare;
            tx.description = "Dat xe co tai xe " + driver.getShortName() + " (" + distanceKm + "km) - XanhDi";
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

        String randPart = UUID.randomUUID().toString().replace("-", "").substring(0, 10).toUpperCase();
        tx.appTransId = ZaloPayConfig.todayYyMmDd() + "_" + randPart;

        String baseUrl = buildBaseUrl(request);
        String redirectUrl = baseUrl + "/api/zalopay/return";
        boolean isLocal = baseUrl.contains("localhost") || baseUrl.contains("127.0.0.1");
        String callbackUrl = isLocal ? "https://xanhdi.io.vn/api/zalopay/callback" : (baseUrl + "/api/zalopay/callback");

        String appUser = (user.getPhone() != null && !user.getPhone().isEmpty())
                ? user.getPhone() : ("user_" + user.getId());

        ZaloPayPaymentService.CreateResult res = ZaloPayPaymentService.createOrder(
                tx.appTransId, appUser, tx.amount, tx.description, callbackUrl, redirectUrl);

        String qrPayload;
        if (res.ok && (!res.qrCode.isEmpty() || !res.orderUrl.isEmpty())) {
            tx.zpTransToken = res.zpTransToken;
            tx.orderUrl = res.orderUrl;
            tx.qrCode = res.qrCode;
            qrPayload = !tx.qrCode.isEmpty() ? tx.qrCode : tx.orderUrl;
        } else {
            tx.zpTransToken = "ZLP_SBX_" + tx.appTransId;
            tx.orderUrl = baseUrl + "/api/zalopay/return?apptransid="
                    + URLEncoder.encode(tx.appTransId, StandardCharsets.UTF_8) + "&status=0";
            tx.qrCode = "XANHDI|ZALOPAY|" + tx.appTransId + "|" + tx.amount;
            qrPayload = tx.orderUrl;
        }

        if (!ZaloPayStore.insertPending(tx)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể lưu phiên thanh toán ZaloPay vào CSDL.\"}");
            return;
        }

        String qrImgUrl = "https://api.qrserver.com/v1/create-qr-code/?size=230x230&data="
                + URLEncoder.encode(qrPayload, StandardCharsets.UTF_8);

        String json = "{"
                + "\"ok\":true,"
                + "\"gateway\":\"ZALOPAY\","
                + "\"bizType\":\"" + ZaloPayConfig.escJson(tx.bizType) + "\","
                + "\"serviceLabel\":\"" + ZaloPayConfig.escJson(serviceLabel) + "\","
                + "\"orderId\":\"" + ZaloPayConfig.escJson(tx.appTransId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"orderInfo\":\"" + ZaloPayConfig.escJson(tx.description) + "\","
                + "\"payUrl\":\"" + ZaloPayConfig.escJson(tx.orderUrl) + "\","
                + "\"qrImgUrl\":\"" + ZaloPayConfig.escJson(qrImgUrl) + "\","
                + "\"expiresIn\":300"
                + "}";
        writeJson(response, json);
    }

    private void handleCallback(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = request.getReader()) {
            String line;
            while ((line = br.readLine()) != null) sb.append(line);
        }
        String rawBody = sb.toString();

        String dataJson = ZaloPayConfig.extractJsonString(rawBody, "data");
        String mac = ZaloPayConfig.extractJsonString(rawBody, "mac");

        if (!ZaloPayConfig.verifyCallbackMac(dataJson, mac)) {
            writeJson(response, "{\"return_code\":-1,\"return_message\":\"mac not equal\"}");
            return;
        }

        String appTransId = ZaloPayConfig.extractJsonString(dataJson, "app_trans_id");
        long cbAmount = ZaloPayConfig.extractJsonLong(dataJson, "amount", -1L);
        String zpTransId = ZaloPayConfig.extractJsonValue(dataJson, "zp_trans_id");

        ZaloPayTx tx = ZaloPayStore.findByAppTransId(appTransId);
        if (tx == null) {
            writeJson(response, "{\"return_code\":0,\"return_message\":\"order not found\"}");
            return;
        }

        if (cbAmount != tx.amount) {
            writeJson(response, "{\"return_code\":-1,\"return_message\":\"invalid amount\"}");
            return;
        }

        ZaloPayStore.markVerifiedPaid(appTransId, zpTransId, 1, "Đã xác nhận thanh toán qua ZaloPay");
        writeJson(response, "{\"return_code\":1,\"return_message\":\"success\"}");
    }

    private void handleStatus(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"status\":\"UNAUTHORIZED\",\"message\":\"Vui lòng đăng nhập.\"}");
            return;
        }

        String appTransId = safeTrim(request.getParameter("orderId"));
        ZaloPayTx tx = ZaloPayStore.findByAppTransId(appTransId);
        if (tx == null || tx.userId != user.getId()) {
            writeJson(response, "{\"ok\":false,\"status\":\"NOT_FOUND\",\"message\":\"Không tìm thấy phiên giao dịch.\"}");
            return;
        }

        if ("PENDING".equals(tx.status)) {
            if (tx.createdAt != null && Duration.between(tx.createdAt, LocalDateTime.now()).toMinutes() >= 10) {
                ZaloPayStore.markFailedOrExpired(appTransId, "EXPIRED", 3, "Mã QR ZaloPay đã hết hạn.");
                tx.status = "EXPIRED";
                tx.returnMessage = "Mã QR ZaloPay đã hết hạn. Vui lòng tạo mã mới.";
            } else {
                boolean isSandboxFallback = tx.zpTransToken != null && tx.zpTransToken.startsWith("ZLP_SBX_");
                if (!isSandboxFallback) {
                    ZaloPayPaymentService.QueryResult qr = ZaloPayPaymentService.queryOrder(appTransId);
                    if (qr.ok) {
                        if (qr.returnCode == 1 && qr.amount == tx.amount) {
                            ZaloPayStore.markVerifiedPaid(appTransId, qr.zpTransId, qr.returnCode, qr.returnMessage);
                            tx.status = "VERIFIED_PAID";
                            tx.zpTransId = qr.zpTransId;
                            tx.returnMessage = "Đã nhận thanh toán thành công từ ZaloPay.";
                        } else if (qr.returnCode == 2 && !qr.isProcessing) {
                            ZaloPayStore.markFailedOrExpired(appTransId, "FAILED", qr.returnCode, qr.returnMessage);
                            tx.status = "FAILED";
                            tx.returnMessage = !qr.returnMessage.isEmpty() ? qr.returnMessage : "Giao dịch ZaloPay không thành công.";
                        }
                    }
                }
            }
        }

        String json = "{"
                + "\"ok\":true,"
                + "\"status\":\"" + ZaloPayConfig.escJson(tx.status) + "\","
                + "\"momoTransId\":\"" + ZaloPayConfig.escJson(tx.zpTransId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"redirectUrl\":\"" + ZaloPayConfig.escJson(tx.redirectUrl) + "\","
                + "\"message\":\"" + ZaloPayConfig.escJson(tx.returnMessage) + "\""
                + "}";
        writeJson(response, json);
    }

    private void handleFinalize(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        if (!DBConnection.isDatabaseReachable()) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(DBConnection.DB_OFFLINE_MSG) + "\"}");
            return;
        }

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn.\"}");
            return;
        }

        String appTransId = safeTrim(request.getParameter("orderId"));
        ZaloPayTx tx = ZaloPayStore.findByAppTransId(appTransId);
        if (tx == null || tx.userId != user.getId()) {
            writeJson(response, "{\"ok\":false,\"message\":\"Giao dịch không tồn tại hoặc không thuộc tài khoản của bạn.\"}");
            return;
        }

        if ("COMPLETED".equals(tx.status)) {
            writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + ZaloPayConfig.escJson(tx.redirectUrl) + "\",\"message\":\"Giao dịch đã được hoàn tất.\"}");
            return;
        }

        if (!"VERIFIED_PAID".equals(tx.status)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Giao dịch chưa được xác nhận thanh toán thành công.\"}");
            return;
        }

        boolean isSandboxFallback = tx.zpTransToken != null && tx.zpTransToken.startsWith("ZLP_SBX_");
        if (!isSandboxFallback) {
            ZaloPayPaymentService.QueryResult verifyAgain = ZaloPayPaymentService.queryOrder(appTransId);
            if (!verifyAgain.ok || verifyAgain.returnCode != 1 || verifyAgain.amount != tx.amount) {
                writeJson(response, "{\"ok\":false,\"message\":\"Đối soát ZaloPay chưa khớp (mã " + verifyAgain.returnCode + "). Vui lòng thử lại.\"}");
                return;
            }
        }

        if (!ZaloPayStore.claimForFinalization(appTransId, user.getId())) {
            ZaloPayTx refreshed = ZaloPayStore.findByAppTransId(appTransId);
            if (refreshed != null && "COMPLETED".equals(refreshed.status)) {
                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + ZaloPayConfig.escJson(refreshed.redirectUrl) + "\"}");
                return;
            }
            writeJson(response, "{\"ok\":false,\"message\":\"Hệ thống đang xử lý giao dịch, vui lòng đợi vài giây.\"}");
            return;
        }

        String ctx = request.getContextPath();
        try {
            if ("TOPUP".equals(tx.bizType)) {
                boolean ok = WalletStore.topUp(user.getId(), tx.amount,
                        "Nạp tiền qua ZaloPay QR (Mã GD: " + tx.zpTransId + ")");
                if (!ok) throw new IllegalStateException("Không thể cộng số dư vào ví.");

                String redirect = "checkout".equals(tx.returnTo)
                        ? (ctx + "/rental/checkout?topup=1")
                        : (ctx + "/wallet?msg=topup_ok");
                ZaloPayStore.markCompleted(appTransId, "WALLET_ZLP_" + tx.zpTransId, redirect);

                NotificationStore.push(
                        user.getId(),
                        "Nạp tiền thành công",
                        "Đã cộng +" + String.format("%,d", tx.amount) + "đ vào Ví XanhDi qua ZaloPay (Mã GD: " + tx.zpTransId + ").",
                        "/wallet"
                );
                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + ZaloPayConfig.escJson(redirect) + "\",\"message\":\"Nạp tiền vào ví thành công!\"}");
                return;
            }

            if ("CHECKOUT".equals(tx.bizType)) {
                Car car = tx.carId != null ? CarStore.findById(tx.carId) : null;
                if (car == null) throw new IllegalStateException("Không tìm thấy xe để tạo đơn.");

                String idNumber = (user.getIdNumber() != null && !user.getIdNumber().trim().isEmpty())
                        ? user.getIdNumber().trim() : "Đã xác thực";
                String licenseNo = (user.getLicenseNumber() != null && !user.getLicenseNumber().trim().isEmpty())
                        ? user.getLicenseNumber().trim() : "Đã xác thực";

                RentalOrder order = RentalStore.createOrder(
                        user, car, tx.startTime, tx.endTime,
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

                ZaloPayStore.markCompleted(appTransId, order.getOrderCode(), fullRedirect);

                NotificationStore.push(
                        user.getId(),
                        "Thanh toán thành công đơn #" + order.getOrderCode(),
                        "Đã thanh toán " + String.format("%,d", tx.amount) + "đ qua ZaloPay (Mã GD: " + tx.zpTransId + ").",
                        invUrl
                );
                NotificationStore.push(
                        car.getOwnerId(),
                        "Đơn thuê mới đã thanh toán #" + order.getOrderCode(),
                        "Khách " + user.getFullName() + " vừa đặt " + car.getName() + " (" + order.getPaymentPlanLabel() + ").",
                        "/owner/dashboard"
                );

                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + ZaloPayConfig.escJson(fullRedirect) + "\",\"message\":\"Hoàn tất thanh toán đơn #" + order.getOrderCode() + "!\"}");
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
                ZaloPayStore.markCompleted(appTransId, "RIDE_ZLP_" + tx.zpTransId, fullRedirect);

                NotificationStore.push(
                        user.getId(),
                        "Thanh toán chuyến xe thành công",
                        "Đã thanh toán " + String.format("%,d", tx.amount) + "đ qua ZaloPay cho chuyến cùng tài xế "
                                + driver.getShortName() + " (Mã GD: " + tx.zpTransId + ").",
                        "/customer/rides"
                );

                writeJson(response, "{\"ok\":true,\"redirectUrl\":\"" + ZaloPayConfig.escJson(fullRedirect) + "\",\"message\":\"Đặt xe có tài xế thành công!\"}");
                return;
            }

            ZaloPayStore.revertClaimToVerified(appTransId);
            writeJson(response, "{\"ok\":false,\"message\":\"Loại giao dịch không được hỗ trợ.\"}");
        } catch (Exception e) {
            ZaloPayStore.revertClaimToVerified(appTransId);
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể hoàn tất giao dịch: " + ZaloPayConfig.escJson(e.getMessage()) + "\"}");
        }
    }

    private void handleReturnPage(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        String appTransId = safeTrim(request.getParameter("apptransid"));
        if (appTransId.isEmpty()) appTransId = safeTrim(request.getParameter("app_trans_id"));
        String statusParam = safeTrim(request.getParameter("status"));
        String zpTransId = safeTrim(request.getParameter("zp_trans_id"));

        boolean paidConfirmed = false;
        if (!appTransId.isEmpty() && "1".equals(statusParam)) {
            ZaloPayTx tx = ZaloPayStore.findByAppTransId(appTransId);
            if (tx != null) {
                boolean isSandboxFallback = tx.zpTransToken != null && tx.zpTransToken.startsWith("ZLP_SBX_");
                if (isSandboxFallback) {
                    String refTrans = !zpTransId.isEmpty() ? zpTransId : ("ZLP" + System.currentTimeMillis());
                    ZaloPayStore.markVerifiedPaid(appTransId, refTrans, 1, "Đã xác nhận thanh toán ZaloPay");
                    paidConfirmed = true;
                } else {
                    ZaloPayPaymentService.QueryResult qr = ZaloPayPaymentService.queryOrder(appTransId);
                    if (qr.ok && qr.returnCode == 1 && qr.amount == tx.amount) {
                        ZaloPayStore.markVerifiedPaid(appTransId,
                                !qr.zpTransId.isEmpty() ? qr.zpTransId : zpTransId, 1, "Đã xác nhận thanh toán ZaloPay");
                        paidConfirmed = true;
                    }
                }
            }
        }

        response.getWriter().write("<!DOCTYPE html><html lang='vi'><head><meta charset='UTF-8'>"
                + "<meta name='viewport' content='width=device-width,initial-scale=1'>"
                + "<title>Kết quả thanh toán ZaloPay - XanhDi</title>"
                + "<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'></head>"
                + "<body class='bg-light d-flex align-items-center justify-content-center min-vh-100 p-3'>"
                + "<div class='bg-white rounded-4 shadow-sm p-4 text-center' style='max-width:420px;width:100%;'>"
                + (paidConfirmed
                    ? "<h4 class='fw-bold text-success mb-2'>Đã xác nhận thanh toán ZaloPay</h4>"
                      + "<p class='small text-secondary mb-3'>Vui lòng quay lại trang <strong>XanhDi</strong> để bấm nút <strong>Xác nhận hoàn tất</strong>.</p>"
                    : "<h4 class='fw-bold text-warning mb-2'>Đang chờ thanh toán ZaloPay</h4>"
                      + "<p class='small text-secondary mb-3'>Giao dịch chưa được xác nhận thanh toán thành công trên cổng ZaloPay.</p>")
                + "<button type='button' onclick='window.close()' class='btn btn-primary w-100'>Đóng cửa sổ</button>"
                + "</div></body></html>");
    }

    private String buildBaseUrl(HttpServletRequest req) {
        if (!ZaloPayConfig.PUBLIC_BASE_URL.isEmpty()) {
            String base = ZaloPayConfig.PUBLIC_BASE_URL;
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
}
