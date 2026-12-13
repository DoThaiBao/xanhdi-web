package com.datvathuexe.controller;

import com.datvathuexe.model.Car;
import com.datvathuexe.model.Invoice;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.User;
import com.datvathuexe.util.CarStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.PaymentGatewayStore;
import com.datvathuexe.util.PaymentGatewayStore.PaymentSession;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;

@WebServlet(
    name = "PaymentGatewayServlet",
    urlPatterns = {"/api/payment/create", "/api/payment/status", "/api/payment/webhook", "/dev-pay"}
)
public class PaymentGatewayServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/api/payment/status".equals(path)) {
            handleStatus(request, response);
            return;
        }

        if ("/dev-pay".equals(path)) {
            String code = request.getParameter("code");
            PaymentSession s = PaymentGatewayStore.find(code);
            request.setAttribute("paySession", s);
            if (s != null) {
                long remainSec = Math.max(0, Duration.between(LocalDateTime.now(), s.expiresAt).getSeconds());
                request.setAttribute("remainSeconds", remainSec);
                request.setAttribute("approveSig", PaymentGatewayStore.signHmacSha256(s.paymentCode + "|APPROVE|" + s.amount));
                request.setAttribute("cancelSig", PaymentGatewayStore.signHmacSha256(s.paymentCode + "|CANCEL|" + s.amount));
            }
            request.getRequestDispatcher("/WEB-INF/views/public/dev-pay.jsp").forward(request, response);
            return;
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        if ("/api/payment/create".equals(path)) {
            handleCreate(request, response);
            return;
        }
        if ("/api/payment/webhook".equals(path)) {
            handleWebhook(request, response, false);
            return;
        }
        if ("/dev-pay".equals(path)) {
            handleWebhook(request, response, true);
            return;
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    private void handleCreate(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession httpSession = request.getSession(false);
        User user = (httpSession != null) ? (User) httpSession.getAttribute("currentUser") : null;
        if (user == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Phiên đăng nhập đã hết hạn.\"}");
            return;
        }

        String type = safeTrim(request.getParameter("type"));
        PaymentSession ps;

        if ("TOPUP".equals(type)) {
            long amount = parseLong(request.getParameter("amount"));
            if (amount < 50_000L) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền nạp tối thiểu 50.000đ.\"}");
                return;
            }
            Map<String, Object> meta = new HashMap<>();
            meta.put("returnTo", request.getParameter("returnTo"));
            ps = PaymentGatewayStore.createSession(
                    user.getId(), user.getFullName(), "TOPUP", amount,
                    "Nạp tiền vào Ví XanhDi", meta);

        } else if ("WITHDRAW".equals(type)) {
            long amount = parseLong(request.getParameter("amount"));
            if (amount < 50_000L) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số tiền rút tối thiểu 50.000đ.\"}");
                return;
            }
            long avail = WalletStore.getAvailableBalance(user.getId());
            if (avail < amount) {
                writeJson(response, "{\"ok\":false,\"message\":\"Số dư khả dụng không đủ để rút.\"}");
                return;
            }
            String bankName = safeTrim(request.getParameter("bankName"));
            String accNum = safeTrim(request.getParameter("accountNumber"));
            String accHolder = safeTrim(request.getParameter("accountHolder")).toUpperCase();
            if (bankName.isEmpty() || accNum.isEmpty()) {
                writeJson(response, "{\"ok\":false,\"message\":\"Vui lòng nhập đầy đủ ngân hàng và số tài khoản nhận.\"}");
                return;
            }
            String bankInfo = bankName + " - " + accNum + (accHolder.isEmpty() ? "" : " (" + accHolder + ")");
            Map<String, Object> meta = new HashMap<>();
            meta.put("bankInfo", bankInfo);
            ps = PaymentGatewayStore.createSession(
                    user.getId(), user.getFullName(), "WITHDRAW", amount,
                    "Rút tiền về " + bankInfo, meta);

        } else if ("CHECKOUT".equals(type)) {
            @SuppressWarnings("unchecked")
            Map<String, Object> draft = (Map<String, Object>) httpSession.getAttribute("PENDING_CHECKOUT");
            if (draft == null || draft.get("carId") == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Không tìm thấy đơn đặt xe nháp. Vui lòng đặt lại.\"}");
                return;
            }
            Car car = CarStore.findById((Integer) draft.get("carId"));
            if (car == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Xe không tồn tại.\"}");
                return;
            }
            LocalDateTime start = (LocalDateTime) draft.get("start");
            LocalDateTime end = (LocalDateTime) draft.get("end");
            if (start == null || end == null) {
                writeJson(response, "{\"ok\":false,\"message\":\"Thời gian thuê không hợp lệ.\"}");
                return;
            }
            if (RentalStore.hasScheduleConflict(car.getId(), start, end)) {
                writeJson(response, "{\"ok\":false,\"message\":\"Khung giờ này vừa có người khác đặt trước.\"}");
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
                writeJson(response, "{\"ok\":false,\"message\":\"" + escJson(vr.message) + "\"}");
                return;
            }

            long grossBeforeVoucher = Math.max(0L, pb.baseAmount - pb.discountAmount + pb.insuranceAmount + pb.deliveryFee);
            long maxPromo = Math.max(0L, Math.round(pb.baseAmount * 0.50) - pb.discountAmount);
            long safeVoucher = Math.max(0L, Math.min(vr.discountAmount, Math.min(maxPromo, grossBeforeVoucher)));
            long finalTotal = Math.max(0L, grossBeforeVoucher - safeVoucher);
            long payNow = "FULL".equals(paymentPlan) ? finalTotal : Math.round(finalTotal * 0.30);

            Map<String, Object> meta = new HashMap<>();
            meta.put("user", user);
            meta.put("carId", car.getId());
            meta.put("start", start);
            meta.put("end", end);
            meta.put("paymentPlan", paymentPlan);
            meta.put("deliveryMode", deliveryMode);
            meta.put("deliveryAddress", deliveryAddress);
            meta.put("includeInsurance", includeInsurance);
            meta.put("kmEstimate", kmEstimate);
            meta.put("voucherCode", safeVoucher > 0 ? voucherCode : null);
            meta.put("safeVoucher", safeVoucher);
            meta.put("httpSession", httpSession);

            ps = PaymentGatewayStore.createSession(
                    user.getId(), user.getFullName(), "CHECKOUT", payNow,
                    ("FULL".equals(paymentPlan) ? "Thanh toán 100%" : "Đặt cọc 30%") + " thuê " + car.getName(),
                    meta);
        } else {
            writeJson(response, "{\"ok\":false,\"message\":\"Loại giao dịch không hợp lệ.\"}");
            return;
        }

        if (ps == null) {
            writeJson(response, "{\"ok\":false,\"message\":\"Không thể tạo phiên thanh toán. Vui lòng thử lại.\"}");
            return;
        }

        String baseUrl = buildBaseUrl(request);
        String payUrl = baseUrl + "/dev-pay?code=" + URLEncoder.encode(ps.paymentCode, StandardCharsets.UTF_8);
        String qrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=220x220&data="
                + URLEncoder.encode(payUrl, StandardCharsets.UTF_8);

        String json = "{"
                + "\"ok\":true,"
                + "\"paymentCode\":\"" + escJson(ps.paymentCode) + "\","
                + "\"amount\":" + ps.amount + ","
                + "\"description\":\"" + escJson(ps.description) + "\","
                + "\"payUrl\":\"" + escJson(payUrl) + "\","
                + "\"qrUrl\":\"" + escJson(qrUrl) + "\","
                + "\"expiresIn\":300"
                + "}";
        writeJson(response, json);
    }

    private void handleStatus(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PaymentSession ps = PaymentGatewayStore.find(request.getParameter("code"));
        if (ps == null) {
            writeJson(response, "{\"ok\":false,\"status\":\"NOT_FOUND\",\"message\":\"Không tìm thấy phiên thanh toán.\"}");
            return;
        }
        String json = "{"
                + "\"ok\":true,"
                + "\"status\":\"" + escJson(ps.status) + "\","
                + "\"redirectUrl\":\"" + escJson(ps.redirectUrl != null ? ps.redirectUrl : "") + "\","
                + "\"message\":\"" + escJson(ps.resultMessage != null ? ps.resultMessage : "") + "\""
                + "}";
        writeJson(response, json);
    }

    private void handleWebhook(HttpServletRequest request, HttpServletResponse response, boolean fromDevPage)
            throws IOException, ServletException {
        String code = safeTrim(request.getParameter("paymentCode"));
        String action = safeTrim(request.getParameter("action")).toUpperCase();
        String signature = safeTrim(request.getParameter("signature"));
        String pin = safeTrim(request.getParameter("pin"));

        PaymentSession ps = PaymentGatewayStore.find(code);
        if (ps == null) {
            respondWebhook(request, response, fromDevPage, false, null, "Không tìm thấy mã giao dịch.");
            return;
        }

        if (fromDevPage && "APPROVE".equals(action) && !"123456".equals(pin)) {
            request.setAttribute("devError", "Mã PIN tài khoản ảo không đúng (mặc định Dev là 123456).");
            doGet(request, response);
            return;
        }

        if (!PaymentGatewayStore.verifySignature(ps.paymentCode, action, ps.amount, signature)) {
            respondWebhook(request, response, fromDevPage, false, ps, "Chữ ký HMAC-SHA256 không hợp lệ!");
            return;
        }

        String ctx = request.getContextPath();
        synchronized (ps) {
            if (!"PENDING".equals(ps.status)) {
                respondWebhook(request, response, fromDevPage, "PAID".equals(ps.status), ps,
                        "Giao dịch đã ở trạng thái: " + ps.status);
                return;
            }

            if ("CANCEL".equals(action)) {
                ps.status = "CANCELLED";
                ps.resultMessage = "Giao dịch đã bị hủy từ cổng thanh toán.";
                respondWebhook(request, response, fromDevPage, true, ps, ps.resultMessage);
                return;
            }

            if (!"APPROVE".equals(action)) {
                respondWebhook(request, response, fromDevPage, false, ps, "Hành động không hợp lệ.");
                return;
            }

            if ("TOPUP".equals(ps.type)) {
                WalletStore.topUp(ps.userId, ps.amount, "Nạp tiền qua Cổng QR Sandbox #" + ps.paymentCode);
                ps.status = "PAID";
                ps.resultMessage = "Nạp tiền thành công +" + String.format("%,d", ps.amount) + "đ vào Ví XanhDi!";
                String back = ps.metadata != null ? String.valueOf(ps.metadata.get("returnTo")) : "";
                ps.redirectUrl = "checkout".equals(back) ? (ctx + "/rental/checkout?topup=1") : (ctx + "/wallet?msg=topup_ok");

            } else if ("WITHDRAW".equals(ps.type)) {
                String bankInfo = ps.metadata != null ? String.valueOf(ps.metadata.get("bankInfo")) : "Ngân hàng liên kết";
                boolean ok = WalletStore.withdraw(ps.userId, ps.amount, bankInfo + " [QR #" + ps.paymentCode + "]");
                if (!ok) {
                    ps.status = "CANCELLED";
                    ps.resultMessage = "Số dư ví không đủ tại thời điểm đối soát.";
                    respondWebhook(request, response, fromDevPage, false, ps, ps.resultMessage);
                    return;
                }
                ps.status = "PAID";
                ps.resultMessage = "Rút tiền thành công -" + String.format("%,d", ps.amount) + "đ về " + bankInfo;
                ps.redirectUrl = ctx + "/wallet?msg=withdraw_ok";

            } else if ("CHECKOUT".equals(ps.type)) {
                User user = (User) ps.metadata.get("user");
                Car car = CarStore.findById((Integer) ps.metadata.get("carId"));
                LocalDateTime start = (LocalDateTime) ps.metadata.get("start");
                LocalDateTime end = (LocalDateTime) ps.metadata.get("end");
                String paymentPlan = (String) ps.metadata.get("paymentPlan");
                String deliveryMode = (String) ps.metadata.get("deliveryMode");
                String deliveryAddress = (String) ps.metadata.get("deliveryAddress");
                String voucherCode = (String) ps.metadata.get("voucherCode");
                Boolean includeInsObj = (Boolean) ps.metadata.get("includeInsurance");
                boolean includeInsurance = Boolean.TRUE.equals(includeInsObj);
                Number kmObj = (Number) ps.metadata.get("kmEstimate");
                int kmEstimate = kmObj != null ? kmObj.intValue() : 0;
                Number svObj = (Number) ps.metadata.get("safeVoucher");
                long safeVoucher = svObj != null ? svObj.longValue() : 0L;

                if (user == null || car == null || start == null || end == null) {
                    ps.status = "CANCELLED";
                    ps.resultMessage = "Dữ liệu đơn hàng không hợp lệ (user/xe/thời gian bị thiếu).";
                    respondWebhook(request, response, fromDevPage, false, ps, ps.resultMessage);
                    return;
                }

                String idNumber = (user.getIdNumber() != null && !user.getIdNumber().trim().isEmpty())
                        ? user.getIdNumber().trim() : "Đã xác thực OTP";
                String licenseNo = (user.getLicenseNumber() != null && !user.getLicenseNumber().trim().isEmpty())
                        ? user.getLicenseNumber().trim() : "GPLX-DEMO";

                RentalOrder order = null;
                try {
                    order = RentalStore.createOrder(
                            user, car, start, end,
                            deliveryMode, deliveryAddress, paymentPlan,
                            idNumber, licenseNo,
                            "BANK", safeVoucher > 0 ? voucherCode : null, safeVoucher);
                } catch (Exception e) {
                    System.err.println("[PaymentGatewayServlet] createOrder (CHECKOUT) failed: " + e.getMessage());
                }

                if (order == null) {
                    ps.status = "CANCELLED";
                    ps.resultMessage = "Không thể tạo đơn thuê xe. Vui lòng thử lại.";
                    respondWebhook(request, response, fromDevPage, false, ps, ps.resultMessage);
                    return;
                }

                HttpSession origSession = (HttpSession) ps.metadata.get("httpSession");
                if (origSession != null) {
                    try { origSession.removeAttribute("PENDING_CHECKOUT"); }
                    catch (IllegalStateException e) { /* session đã invalidate — bỏ qua */ }
                }

                Invoice latestInv = (order.getInvoices() != null && !order.getInvoices().isEmpty())
                        ? order.getInvoices().get(order.getInvoices().size() - 1) : null;
                String invUrl = (latestInv != null) ? ("/invoice?code=" + latestInv.getInvoiceCode()) : "/customer/rentals";

                NotificationStore.push(
                        user.getId(),
                        "Thanh toán QR thành công #" + order.getOrderCode(),
                        "Đã nhận " + String.format("%,d", ps.amount) + "đ qua Cổng QR Sandbox (#" + ps.paymentCode + ").",
                        invUrl
                );
                NotificationStore.push(
                        car.getOwnerId(),
                        "Đơn thuê đã thanh toán QR #" + order.getOrderCode(),
                        "Khách " + user.getFullName() + " vừa đặt " + car.getName() + " (" + order.getPaymentPlanLabel() + ").",
                        "/owner/dashboard"
                );

                ps.status = "PAID";
                ps.resultMessage = "Thanh toán đơn #" + order.getOrderCode() + " thành công!";
                ps.redirectUrl = ctx + invUrl + (latestInv != null ? "&created=1" : "");
            }
        }

        respondWebhook(request, response, fromDevPage, true, ps, ps.resultMessage);
    }

    private void respondWebhook(HttpServletRequest request, HttpServletResponse response,
                                boolean fromDevPage, boolean ok, PaymentSession ps, String msg)
            throws IOException, ServletException {
        if (fromDevPage) {
            request.setAttribute("paySession", ps);
            request.setAttribute("devMsg", msg);
            request.getRequestDispatcher("/WEB-INF/views/public/dev-pay.jsp").forward(request, response);
        } else {
            response.setContentType("application/json;charset=UTF-8");
            writeJson(response, "{\"ok\":" + ok + ",\"status\":\"" + escJson(ps != null ? ps.status : "ERROR")
                    + "\",\"message\":\"" + escJson(msg) + "\"}");
        }
    }

    private String buildBaseUrl(HttpServletRequest req) {
        String forwardedProto = req.getHeader("X-Forwarded-Proto");
        String scheme = (forwardedProto != null && !forwardedProto.isEmpty()) ? forwardedProto : req.getScheme();

        String forwardedHost = req.getHeader("X-Forwarded-Host");
        String host = (forwardedHost != null && !forwardedHost.isEmpty()) ? forwardedHost : req.getServerName();

        int port = req.getServerPort();
        boolean defaultPort = ("http".equalsIgnoreCase(scheme) && port == 80)
                || ("https".equalsIgnoreCase(scheme) && port == 443);
        boolean hostHasPort = host.contains(":");
        return scheme + "://" + host + ((defaultPort || hostHasPort) ? "" : ":" + port) + req.getContextPath();
    }

    private void writeJson(HttpServletResponse resp, String json) throws IOException {
        resp.getWriter().write(json);
    }

    private long parseLong(String s) {
        if (s == null || s.trim().isEmpty()) return 0L;
        try { return Long.parseLong(s.trim()); } catch (NumberFormatException e) { return 0L; }
    }

    private String safeTrim(String s) {
        return s == null ? "" : s.trim();
    }

    private String escJson(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"':  sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }
}