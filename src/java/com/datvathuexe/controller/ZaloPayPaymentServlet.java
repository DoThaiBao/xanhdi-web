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
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.ThreadLocalRandom;

@WebServlet(
    name = "ZaloPayPaymentServlet",
    urlPatterns = {
        "/api/zalopay/create",
        "/api/zalopay/callback",
        "/api/zalopay/status",
        "/api/zalopay/finalize",
        "/api/zalopay/return",
        "/api/zalopay/active",
        "/api/zalopay/cancel"
    }
)
public class ZaloPayPaymentServlet extends HttpServlet {

    private static final ZoneId APP_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        switch (path) {
            case "/api/zalopay/status":
                handleStatus(request, response);
                break;
            case "/api/zalopay/active":
                handleActive(request, response);
                break;
            case "/api/zalopay/return":
                handleReturnPage(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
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
            case "/api/zalopay/cancel":
                handleCancel(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // 1. TẠO HOẶC TÁI SỬ DỤNG PHIÊN QR ZALOPAY (CHỐNG SPAM LÀM PHÌNH CSDL)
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

        // Kiểm tra phiên đang mở hoặc vừa thanh toán xong chưa chốt của user này
        ZaloPayTx existing = ZaloPayStore.findActiveByUser(user.getId());
        if (existing != null) {
            if ("PENDING".equals(existing.status)) {
                syncPendingWithZaloPay(existing);
            }
            if ("VERIFIED_PAID".equals(existing.status)) {
                ZaloPayPaymentService.QueryResult checkReal = ZaloPayPaymentService.queryOrder(existing.appTransId);
                if (checkReal.ok && checkReal.returnCode == 1 && checkReal.amount == existing.amount) {
                    writeTxJson(response, existing, true, "Giao dịch trước đã thanh toán thành công! Đang mở để hoàn tất xuất hóa đơn.");
                    return;
                } else {
                    ZaloPayStore.markFailedOrExpired(existing.appTransId, "FAILED", checkReal.returnCode,
                            "Phiên cũ không khớp đối soát ZaloPay.");
                    existing = null;
                }
            }
        }

        String bizType = safeTrim(request.getParameter("type")).toUpperCase();
        ZaloPayTx tx = new ZaloPayTx();
        tx.userId = user.getId();
        tx.bizType = bizType;

        if ("TOPUP".equals(bizType)) {
            long amount = parseLong(request.getParameter("amount"));
            if (amount < 50_000L || amount > ZaloPayConfig.MAX_AMOUNT) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền nạp qua ZaloPay phải từ 50.000đ đến 50.000.000đ.\"}");
                return;
            }
            tx.amount = amount;
            tx.description = "Nap vi XanhDi - " + user.getPhone();
            tx.returnTo = safeTrim(request.getParameter("returnTo"));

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
            if (pickupTime.isBefore(LocalDateTime.now(APP_ZONE).plusMinutes(30))) {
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
            VoucherStore.VoucherResult vr = VoucherStore.validateAndCalc(
                    voucherCode, "BANK", fb.baseFare, fb.evDiscount, fb.subtotalBeforeVoucher);
            if (!vr.valid) {
                writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(vr.message) + "\"}");
                return;
            }

            long finalFare = Math.max(0L, fb.subtotalBeforeVoucher - vr.discountAmount);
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
            tx.voucherCode = vr.discountAmount > 0 ? voucherCode : null;
            tx.voucherDiscount = vr.discountAmount;

        } else {
            writeJson(response, "{\"ok\":false,\"message\":\"Loại giao dịch không hợp lệ.\"}");
            return;
        }

        // CHỐNG SPAM CSDL: nếu đã có phiên PENDING còn hạn -> tái sử dụng nếu cùng đơn, hoặc chặn nếu khác đơn
        if (existing != null && "PENDING".equals(existing.status)) {
            boolean sameOrder = Objects.equals(existing.bizType, tx.bizType)
                    && existing.amount == tx.amount
                    && Objects.equals(existing.carId, tx.carId)
                    && Objects.equals(existing.driverId, tx.driverId);

            if (sameOrder) {
                writeTxJson(response, existing, true, "Đang mở lại mã QR ZaloPay còn hạn (không tạo trùng).");
                return;
            } else {
                writeJson(response, "{"
                        + "\"ok\":false,"
                        + "\"hasActivePending\":true,"
                        + "\"activeOrderId\":\"" + ZaloPayConfig.escJson(existing.appTransId) + "\","
                        + "\"message\":\"Bạn đang có 1 giao dịch ZaloPay chờ thanh toán ("
                        + ZaloPayConfig.escJson(existing.description) + " - "
                        + String.format("%,d", existing.amount)
                        + "đ). Vui lòng tiếp tục thanh toán ở góc dưới màn hình hoặc hủy phiên cũ trước khi tạo mã mới.\""
                        + "}");
                return;
            }
        }

        // Tạo mã app_trans_id chuẩn số yyMMdd_xxxxxx của ZaloPay v2
        int randNum = ThreadLocalRandom.current().nextInt(100_000, 999_999);
        tx.appTransId = ZaloPayConfig.todayYyMmDd() + "_" + randNum;

        String baseUrl = buildBaseUrl(request);
        String redirectUrl = baseUrl + "/api/zalopay/return";
        boolean isLocal = baseUrl.contains("localhost") || baseUrl.contains("127.0.0.1");
        String callbackUrl = isLocal ? "https://xanhdi.io.vn/api/zalopay/callback" : (baseUrl + "/api/zalopay/callback");

        String appUser = (user.getPhone() != null && !user.getPhone().isEmpty())
                ? user.getPhone() : ("user_" + user.getId());

        ZaloPayPaymentService.CreateResult res = ZaloPayPaymentService.createOrder(
                tx.appTransId, appUser, tx.amount, tx.description, callbackUrl, redirectUrl);

        if (!res.ok) {
            writeJson(response, "{\"ok\":false,\"message\":\"" + ZaloPayConfig.escJson(res.returnMessage) + "\"}");
            return;
        }

        tx.zpTransToken = res.zpTransToken;
        tx.orderUrl = res.orderUrl;
        tx.qrCode = res.qrCode;
        tx.status = "PENDING";
        tx.createdAt = LocalDateTime.now(APP_ZONE);
        tx.elapsedSeconds = 0L;
        tx.fetchedAt = Instant.now();

        if (!ZaloPayStore.insertPending(tx)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể lưu phiên thanh toán ZaloPay vào CSDL.\"}");
            return;
        }

        ZaloPayTx saved = ZaloPayStore.findByAppTransId(tx.appTransId);
        if (saved != null) {
            tx.createdAt = saved.createdAt;
            tx.elapsedSeconds = saved.elapsedSeconds;
            tx.fetchedAt = saved.fetchedAt;
        }

        writeTxJson(response, tx, false, "");
    }

    // 2. API LẤY GIAO DỊCH DANG DỞ CỦA USER TRÊN MỌI TRANG (CHỐNG MẤT TRẮNG KHI THOÁT TRANG / TẮT MODAL)
    private void handleActive(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null || !DBConnection.isDatabaseReachable()) {
            writeJson(response, "{\"ok\":true,\"hasActive\":false}");
            return;
        }

        ZaloPayTx active = ZaloPayStore.findActiveByUser(user.getId());
        if (active == null) {
            writeJson(response, "{\"ok\":true,\"hasActive\":false}");
            return;
        }

        // Chủ động đồng bộ 1 nhịp với ZaloPay đề phòng khách vừa quét xong trên ZaloPayQC rồi mới quay lại web
        syncPendingWithZaloPay(active);
        if (!"PENDING".equals(active.status) && !"VERIFIED_PAID".equals(active.status)) {
            writeJson(response, "{\"ok\":true,\"hasActive\":false}");
            return;
        }

        long remain = calcRemainSeconds(active);
        String qrPayload = (active.qrCode != null && !active.qrCode.isEmpty()) ? active.qrCode : active.orderUrl;
        String qrImgUrl = "https://api.qrserver.com/v1/create-qr-code/?size=230x230&data="
                + URLEncoder.encode(qrPayload != null ? qrPayload : "", StandardCharsets.UTF_8);

        String json = "{"
                + "\"ok\":true,"
                + "\"hasActive\":true,"
                + "\"gateway\":\"ZALOPAY\","
                + "\"status\":\"" + ZaloPayConfig.escJson(active.status) + "\","
                + "\"orderId\":\"" + ZaloPayConfig.escJson(active.appTransId) + "\","
                + "\"zpTransId\":\"" + ZaloPayConfig.escJson(active.zpTransId) + "\","
                + "\"bizType\":\"" + ZaloPayConfig.escJson(active.bizType) + "\","
                + "\"serviceLabel\":\"" + ZaloPayConfig.escJson(resolveServiceLabel(active.bizType)) + "\","
                + "\"amount\":" + active.amount + ","
                + "\"orderInfo\":\"" + ZaloPayConfig.escJson(active.description) + "\","
                + "\"payUrl\":\"" + ZaloPayConfig.escJson(active.orderUrl) + "\","
                + "\"qrImgUrl\":\"" + ZaloPayConfig.escJson(qrImgUrl) + "\","
                + "\"expiresIn\":" + remain
                + "}";
        writeJson(response, json);
    }

    // 3. HỦY PHIÊN PENDING CŨ KHI NGƯỜI DÙNG MUỐN ĐỔI ĐƠN KHÁC
    private void handleCancel(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Vui lòng đăng nhập.\"}");
            return;
        }
        String orderId = safeTrim(request.getParameter("orderId"));
        ZaloPayTx tx = ZaloPayStore.findByAppTransId(orderId);
        if (tx == null || tx.userId != user.getId()) {
            writeJson(response, "{\"ok\":false,\"message\":\"Không tìm thấy phiên giao dịch.\"}");
            return;
        }
        // Kiểm tra lần cuối với ZaloPay: nếu khách đã chuyển tiền rồi thì KHÔNG được hủy!
        syncPendingWithZaloPay(tx);
        if ("VERIFIED_PAID".equals(tx.status)) {
            writeJson(response, "{\"ok\":false,\"alreadyPaid\":true,\"message\":\"Giao dịch này đã được ZaloPay xác nhận thanh toán thành công, không thể hủy! Vui lòng bấm Hoàn tất.\"}");
            return;
        }
        boolean cancelled = ZaloPayStore.cancelPending(orderId, user.getId());
        writeJson(response, "{\"ok\":" + cancelled + ",\"message\":\"" + (cancelled ? "Đã hủy phiên chờ thanh toán." : "Không thể hủy phiên này.") + "\"}");
    }

    // 4. WEBHOOK CALLBACK TỪ ZALOPAY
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

        ZaloPayStore.markVerifiedPaid(appTransId, zpTransId, 1, "ZaloPay đã xác nhận thanh toán thành công.");
        writeJson(response, "{\"return_code\":1,\"return_message\":\"success\"}");
    }

    // 5. POLLING TRẠNG THÁI (ĐỐI SOÁT TRỰC TIẾP VỚI ZALOPAY QUERY API)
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

        syncPendingWithZaloPay(tx);

        String json = "{"
                + "\"ok\":true,"
                + "\"status\":\"" + ZaloPayConfig.escJson(tx.status) + "\","
                + "\"zpTransId\":\"" + ZaloPayConfig.escJson(tx.zpTransId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"redirectUrl\":\"" + ZaloPayConfig.escJson(tx.redirectUrl) + "\","
                + "\"message\":\"" + ZaloPayConfig.escJson(tx.returnMessage) + "\""
                + "}";
        writeJson(response, json);
    }

    // 6. CHỐT ĐƠN & XUẤT HÓA ĐƠN VÀO CSDL (KHÓA NGUYÊN TỬ CHỐNG TRÙNG)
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

        if ("PENDING".equals(tx.status)) {
            syncPendingWithZaloPay(tx);
        }

        if (!"VERIFIED_PAID".equals(tx.status)) {
            writeJson(response, "{\"ok\":false,\"message\":\"Giao dịch chưa được ZaloPay xác nhận thanh toán thành công.\"}");
            return;
        }

        // Đối soát lại lần 2 trực tiếp với ZaloPay trước khi ghi đơn vào MySQL
        ZaloPayPaymentService.QueryResult verifyAgain = ZaloPayPaymentService.queryOrder(appTransId);
        if (!verifyAgain.ok || verifyAgain.returnCode != 1 || verifyAgain.amount != tx.amount) {
            writeJson(response, "{\"ok\":false,\"message\":\"Đối soát ZaloPay chưa khớp (mã " + verifyAgain.returnCode + "). Vui lòng thử lại.\"}");
            return;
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
                        "Nạp tiền ZaloPay thành công",
                        "Đã cộng +" + String.format("%,d", tx.amount) + "đ vào Ví XanhDi (Mã GD: " + tx.zpTransId + ").",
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
                        "Thanh toán ZaloPay thành công #" + order.getOrderCode(),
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
                        tx.startTime != null ? tx.startTime : LocalDateTime.now(APP_ZONE).plusHours(1),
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

    // 7. TRANG ĐÓN REDIRECT TỪ CỔNG ZALOPAY
    private void handleReturnPage(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("text/html;charset=UTF-8");
        String appTransId = safeTrim(request.getParameter("apptransid"));
        if (appTransId.isEmpty()) appTransId = safeTrim(request.getParameter("app_trans_id"));

        boolean paidConfirmed = false;
        if (!appTransId.isEmpty()) {
            ZaloPayTx tx = ZaloPayStore.findByAppTransId(appTransId);
            if (tx != null) {
                syncPendingWithZaloPay(tx);
                paidConfirmed = "VERIFIED_PAID".equals(tx.status) || "COMPLETED".equals(tx.status);
            }
        }

        response.getWriter().write("<!DOCTYPE html><html lang='vi'><head><meta charset='UTF-8'>"
                + "<meta name='viewport' content='width=device-width,initial-scale=1'>"
                + "<title>Kết quả thanh toán ZaloPay - XanhDi</title>"
                + "<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css' rel='stylesheet'></head>"
                + "<body class='bg-light d-flex align-items-center justify-content-center min-vh-100 p-3'>"
                + "<div class='bg-white rounded-4 shadow-sm p-4 text-center' style='max-width:420px;width:100%;'>"
                + (paidConfirmed
                    ? "<h4 class='fw-bold text-success mb-2'>ZaloPay đã xác nhận thanh toán!</h4>"
                      + "<p class='small text-secondary mb-3'>Vui lòng quay lại tab <strong>XanhDi</strong> để hoàn tất và xuất hóa đơn.</p>"
                    : "<h4 class='fw-bold text-warning mb-2'>Giao dịch đang chờ hoặc chưa hoàn tất</h4>"
                      + "<p class='small text-secondary mb-3'>Nếu bạn vừa chuyển tiền, vui lòng quay lại tab <strong>XanhDi</strong> để hệ thống tự đối soát.</p>")
                + "<button type='button' onclick='window.close()' class='btn btn-primary w-100'>Đóng cửa sổ</button>"
                + "</div></body></html>");
    }

    /** Hỏi trực tiếp ZaloPay Query API và cập nhật trạng thái tx nếu đã thanh toán / thất bại / hết hạn */
    private void syncPendingWithZaloPay(ZaloPayTx tx) {
        if (tx == null || !"PENDING".equals(tx.status)) return;

        ZaloPayPaymentService.QueryResult qr = ZaloPayPaymentService.queryOrder(tx.appTransId);
        if (qr.ok) {
            if (qr.returnCode == 1 && qr.amount == tx.amount) {
                ZaloPayStore.markVerifiedPaid(tx.appTransId, qr.zpTransId, qr.returnCode, qr.returnMessage);
                tx.status = "VERIFIED_PAID";
                tx.zpTransId = qr.zpTransId;
                tx.returnMessage = "ZaloPay đã xác nhận thanh toán thành công.";
                return;
            }
            if (qr.returnCode == 2 && !qr.isProcessing) {
                ZaloPayStore.markFailedOrExpired(tx.appTransId, "FAILED", qr.returnCode, qr.returnMessage);
                tx.status = "FAILED";
                tx.returnMessage = !qr.returnMessage.isEmpty() ? qr.returnMessage : "Giao dịch ZaloPay đã bị hủy hoặc thất bại.";
                return;
            }
        }

        if (calcRemainSeconds(tx) <= 0) {
            ZaloPayStore.markFailedOrExpired(tx.appTransId, "EXPIRED", 3, "Mã QR ZaloPay đã hết hạn.");
            tx.status = "EXPIRED";
            tx.returnMessage = "Mã QR ZaloPay đã hết hạn. Vui lòng tạo mã mới.";
        }
    }

    private long calcRemainSeconds(ZaloPayTx tx) {
        if (tx == null) return ZaloPayStore.PENDING_TTL_SECONDS;
        if (tx.fetchedAt != null) {
            long sinceFetch = Math.max(0L, Duration.between(tx.fetchedAt, Instant.now()).getSeconds());
            long totalElapsed = Math.max(0L, tx.elapsedSeconds) + sinceFetch;
            return Math.max(0L, ZaloPayStore.PENDING_TTL_SECONDS - totalElapsed);
        }
        if (tx.createdAt == null) return ZaloPayStore.PENDING_TTL_SECONDS;
        long elapsed = Math.max(0L, Duration.between(tx.createdAt.atZone(APP_ZONE).toInstant(), Instant.now()).getSeconds());
        return Math.max(0L, ZaloPayStore.PENDING_TTL_SECONDS - elapsed);
    }

    private void writeTxJson(HttpServletResponse response, ZaloPayTx tx, boolean reused, String note) throws IOException {
        String qrPayload = (tx.qrCode != null && !tx.qrCode.isEmpty()) ? tx.qrCode : tx.orderUrl;
        String qrImgUrl = "https://api.qrserver.com/v1/create-qr-code/?size=230x230&data="
                + URLEncoder.encode(qrPayload != null ? qrPayload : "", StandardCharsets.UTF_8);

        String json = "{"
                + "\"ok\":true,"
                + "\"gateway\":\"ZALOPAY\","
                + "\"reused\":" + reused + ","
                + "\"status\":\"" + ZaloPayConfig.escJson(tx.status) + "\","
                + "\"zpTransId\":\"" + ZaloPayConfig.escJson(tx.zpTransId) + "\","
                + "\"bizType\":\"" + ZaloPayConfig.escJson(tx.bizType) + "\","
                + "\"serviceLabel\":\"" + ZaloPayConfig.escJson(resolveServiceLabel(tx.bizType)) + "\","
                + "\"orderId\":\"" + ZaloPayConfig.escJson(tx.appTransId) + "\","
                + "\"amount\":" + tx.amount + ","
                + "\"orderInfo\":\"" + ZaloPayConfig.escJson(tx.description) + "\","
                + "\"payUrl\":\"" + ZaloPayConfig.escJson(tx.orderUrl) + "\","
                + "\"qrImgUrl\":\"" + ZaloPayConfig.escJson(qrImgUrl) + "\","
                + "\"expiresIn\":" + calcRemainSeconds(tx) + ","
                + "\"message\":\"" + ZaloPayConfig.escJson(note) + "\""
                + "}";
        writeJson(response, json);
    }

    private String resolveServiceLabel(String bizType) {
        if ("TOPUP".equals(bizType)) return "Nạp Ví XanhDi";
        if ("CHECKOUT".equals(bizType)) return "Thuê xe tự lái";
        if ("RIDE".equals(bizType)) return "Đặt xe có tài xế";
        return "Thanh toán XanhDi";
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