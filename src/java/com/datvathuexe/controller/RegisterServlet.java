package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.UserStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.security.SecureRandom;
import java.util.regex.Pattern;

@WebServlet(
    name = "RegisterServlet",
    urlPatterns = {
        "/register",
        "/register/driver",
        "/register/owner",
        "/register/verify-otp",
        "/register/resend-otp"
    }
)
public class RegisterServlet extends HttpServlet {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^0(3|5|7|8|9)[0-9]{8}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern CCCD_PATTERN  = Pattern.compile("^[0-9]{12}$");

    private static final long OTP_TTL_MS      = 120_000L;
    private static final long OTP_COOLDOWN_MS = 60_000L;
    private static final int  OTP_MAX_TRIES   = 5;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        switch (path) {
            case "/register":
                String roleParam = request.getParameter("role");
                if ("DRIVER".equalsIgnoreCase(roleParam)) {
                    response.sendRedirect(ctx + "/register/driver");
                    return;
                }
                if ("OWNER".equalsIgnoreCase(roleParam)) {
                    response.sendRedirect(ctx + "/register/owner");
                    return;
                }
                checkDbBeforeShow(request);
                request.getRequestDispatcher("/WEB-INF/views/auth/register-customer.jsp").forward(request, response);
                break;

            case "/register/driver":
                checkDbBeforeShow(request);
                request.getRequestDispatcher("/WEB-INF/views/auth/register-driver.jsp").forward(request, response);
                break;

            case "/register/owner":
                checkDbBeforeShow(request);
                request.getRequestDispatcher("/WEB-INF/views/auth/register-owner.jsp").forward(request, response);
                break;

            case "/register/verify-otp":
                showVerifyOtpPage(request, response);
                break;

            default:
                response.sendRedirect(ctx + "/register");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        switch (path) {
            case "/register":
                handleRegisterForm(request, response, "CUSTOMER", "/WEB-INF/views/auth/register-customer.jsp");
                break;
            case "/register/driver":
                handleRegisterForm(request, response, "DRIVER", "/WEB-INF/views/auth/register-driver.jsp");
                break;
            case "/register/owner":
                handleRegisterForm(request, response, "OWNER", "/WEB-INF/views/auth/register-owner.jsp");
                break;
            case "/register/verify-otp":
                handleVerifyOtpSubmit(request, response);
                break;
            case "/register/resend-otp":
                handleResendOtp(request, response);
                break;
            default:
                response.sendRedirect(request.getContextPath() + "/register");
                break;
        }
    }

    private void checkDbBeforeShow(HttpServletRequest request) {
        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            request.setAttribute("error", DBConnection.DB_OFFLINE_MSG);
        }
    }

    private void handleRegisterForm(HttpServletRequest request, HttpServletResponse response,
                                    String role, String formJsp) throws ServletException, IOException {
        String fullName      = trim(request.getParameter("fullName"));
        String phone         = trim(request.getParameter("phone"));
        String email         = trim(request.getParameter("email"));
        String password      = request.getParameter("password") == null ? "" : request.getParameter("password");
        String confirmPass   = request.getParameter("confirmPassword") == null ? "" : request.getParameter("confirmPassword");
        String agreeTerms    = request.getParameter("agreeTerms");

        String idNumber      = trim(request.getParameter("idNumber"));
        String licenseNumber = trim(request.getParameter("licenseNumber"));
        String licenseClass  = trim(request.getParameter("licenseClass"));
        String operatingArea = trim(request.getParameter("operatingArea"));
        String vehicleInfo   = trim(request.getParameter("vehicleInfo"));

        // Kiểm tra kết nối CSDL trước tiên
        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            forwardRegisterError(request, response, formJsp, DBConnection.DB_OFFLINE_MSG,
                    fullName, phone, email, idNumber, licenseNumber, licenseClass, operatingArea, vehicleInfo);
            return;
        }

        String error = null;
        if (fullName.length() < 2) {
            error = "Vui lòng nhập họ và tên đầy đủ.";
        } else if (!PHONE_PATTERN.matcher(phone).matches()) {
            error = "Số điện thoại Việt Nam không hợp lệ (10 chữ số, bắt đầu 03/05/07/08/09).";
        } else if (UserStore.existsByPhone(phone)) {
            error = "Số điện thoại này đã được đăng ký tài khoản XanhDi.";
        } else if (!email.isEmpty() && !EMAIL_PATTERN.matcher(email).matches()) {
            error = "Địa chỉ email không đúng định dạng.";
        } else if (password.length() < 8 || !password.matches(".*[A-Za-z].*") || !password.matches(".*[0-9].*")) {
            error = "Mật khẩu phải có ít nhất 8 ký tự, gồm cả chữ và số.";
        } else if (!password.equals(confirmPass)) {
            error = "Mật khẩu nhập lại không khớp.";
        } else if (agreeTerms == null) {
            error = "Bạn cần đồng ý với điều khoản dịch vụ của XanhDi.";
        }

        if (error == null && ("DRIVER".equals(role) || "OWNER".equals(role))) {
            if (!CCCD_PATTERN.matcher(idNumber).matches()) {
                error = "Số CCCD gắn chip phải gồm đúng 12 chữ số.";
            } else if (operatingArea.isEmpty()) {
                error = "Vui lòng chọn khu vực hoạt động.";
            }
        }
        if (error == null && "DRIVER".equals(role)) {
            if (!CCCD_PATTERN.matcher(licenseNumber).matches()) {
                error = "Số Giấy phép lái xe phải gồm đúng 12 chữ số.";
            } else if (licenseClass.isEmpty()) {
                error = "Vui lòng chọn hạng GPLX.";
            }
        }
        if (error == null && "OWNER".equals(role)) {
            if (vehicleInfo.length() < 4) {
                error = "Vui lòng nhập dòng xe và biển số dự kiến cho thuê.";
            }
        }

        if (error != null) {
            forwardRegisterError(request, response, formJsp, error,
                    fullName, phone, email, idNumber, licenseNumber, licenseClass, operatingArea, vehicleInfo);
            return;
        }

        User pendingUser = new User();
        pendingUser.setFullName(fullName);
        pendingUser.setPhone(phone);
        pendingUser.setEmail(email);
        pendingUser.setPasswordHash(UserStore.hashPassword(password));
        pendingUser.setRole(role);
        pendingUser.setPhoneVerified(false);

        if ("CUSTOMER".equals(role)) {
            pendingUser.setApprovalStatus("APPROVED");
        } else {
            pendingUser.setApprovalStatus("PENDING_APPROVAL");
            pendingUser.setIdNumber(idNumber);
            pendingUser.setOperatingArea(operatingArea);
            if ("DRIVER".equals(role)) {
                pendingUser.setLicenseNumber(licenseNumber);
                pendingUser.setLicenseClass(licenseClass);
            } else {
                pendingUser.setVehicleInfo(vehicleInfo);
            }
        }

        HttpSession session = request.getSession(true);
        session.setAttribute("PENDING_REG_USER", pendingUser);
        issueNewOtp(session);

        response.sendRedirect(request.getContextPath() + "/register/verify-otp");
    }

    private void showVerifyOtpPage(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User pendingUser = (session != null) ? (User) session.getAttribute("PENDING_REG_USER") : null;

        if (pendingUser == null) {
            response.sendRedirect(request.getContextPath() + "/register");
            return;
        }

        checkDbBeforeShow(request);
        prepareOtpViewAttributes(request, session, pendingUser);
        request.getRequestDispatcher("/WEB-INF/views/auth/verify-otp.jsp").forward(request, response);
    }

    private void handleVerifyOtpSubmit(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User pendingUser = (session != null) ? (User) session.getAttribute("PENDING_REG_USER") : null;

        if (pendingUser == null) {
            response.sendRedirect(request.getContextPath() + "/register");
            return;
        }

        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            request.setAttribute("error", DBConnection.DB_OFFLINE_MSG);
            prepareOtpViewAttributes(request, session, pendingUser);
            request.getRequestDispatcher("/WEB-INF/views/auth/verify-otp.jsp").forward(request, response);
            return;
        }

        String otpInput   = trim(request.getParameter("otpCode"));
        String savedOtp   = (String) session.getAttribute("REG_OTP_CODE");
        Long expireAt     = (Long) session.getAttribute("REG_OTP_EXPIRE_AT");
        Integer triesObj  = (Integer) session.getAttribute("REG_OTP_TRIES");
        int tries         = (triesObj == null) ? 0 : triesObj;

        String error = null;
        if (savedOtp == null || expireAt == null || System.currentTimeMillis() > expireAt) {
            error = "Mã OTP đã hết hạn (quá 2 phút). Vui lòng bấm Gửi lại mã mới.";
        } else if (tries >= OTP_MAX_TRIES) {
            error = "Bạn đã nhập sai quá 5 lần. Vui lòng bấm Gửi lại mã mới.";
        } else if (!savedOtp.equals(otpInput)) {
            tries++;
            session.setAttribute("REG_OTP_TRIES", tries);
            int remain = OTP_MAX_TRIES - tries;
            error = (remain > 0)
                    ? "Mã OTP chưa chính xác. Bạn còn " + remain + " lần thử."
                    : "Bạn đã nhập sai quá 5 lần. Vui lòng bấm Gửi lại mã mới.";
        } else if (UserStore.existsByPhone(pendingUser.getPhone())) {
            clearPendingSession(session);
            response.sendRedirect(request.getContextPath() + "/register");
            return;
        }

        if (error != null) {
            request.setAttribute("error", error);
            prepareOtpViewAttributes(request, session, pendingUser);
            request.getRequestDispatcher("/WEB-INF/views/auth/verify-otp.jsp").forward(request, response);
            return;
        }

        pendingUser.setPhoneVerified(true);
        User saved = UserStore.save(pendingUser);
        if (saved == null || saved.getId() <= 0) {
            request.setAttribute("dbOffline", true);
            request.setAttribute("error", DBConnection.DB_OFFLINE_MSG);
            prepareOtpViewAttributes(request, session, pendingUser);
            request.getRequestDispatcher("/WEB-INF/views/auth/verify-otp.jsp").forward(request, response);
            return;
        }

        clearPendingSession(session);
        session.setAttribute("currentUser", saved);

        String ctx = request.getContextPath();
        if ("DRIVER".equals(saved.getRole())) {
            response.sendRedirect(ctx + "/driver/waiting-rides?welcome=1");
        } else if ("OWNER".equals(saved.getRole())) {
            response.sendRedirect(ctx + "/owner/dashboard?welcome=1");
        } else {
            response.sendRedirect(ctx + "/home?registered=1");
        }
    }

    private void handleResendOtp(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        if (!DBConnection.isDatabaseReachable()) {
            response.getWriter().write("{\"ok\":false,\"message\":\"" + DBConnection.DB_OFFLINE_MSG + "\"}");
            return;
        }

        HttpSession session = request.getSession(false);
        User pendingUser = (session != null) ? (User) session.getAttribute("PENDING_REG_USER") : null;

        if (pendingUser == null) {
            response.getWriter().write("{\"ok\":false,\"message\":\"Phiên đăng ký đã hết hạn, vui lòng quay lại đăng ký.\"}");
            return;
        }

        Long lastSent = (Long) session.getAttribute("REG_OTP_SENT_AT");
        long now = System.currentTimeMillis();
        if (lastSent != null && (now - lastSent) < OTP_COOLDOWN_MS) {
            long waitSec = (OTP_COOLDOWN_MS - (now - lastSent)) / 1000 + 1;
            response.getWriter().write("{\"ok\":false,\"message\":\"Vui lòng đợi " + waitSec + " giây để gửi lại mã.\"}");
            return;
        }

        String newOtp = issueNewOtp(session);
        response.getWriter().write("{\"ok\":true,\"message\":\"Đã gửi lại mã OTP mới!\",\"demoOtp\":\"" + newOtp + "\"}");
    }

    private void forwardRegisterError(HttpServletRequest request, HttpServletResponse response,
                                      String formJsp, String error,
                                      String fullName, String phone, String email,
                                      String idNumber, String licenseNumber, String licenseClass,
                                      String operatingArea, String vehicleInfo)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("fFullName", fullName);
        request.setAttribute("fPhone", phone);
        request.setAttribute("fEmail", email);
        request.setAttribute("fIdNumber", idNumber);
        request.setAttribute("fLicenseNumber", licenseNumber);
        request.setAttribute("fLicenseClass", licenseClass);
        request.setAttribute("fOperatingArea", operatingArea);
        request.setAttribute("fVehicleInfo", vehicleInfo);
        request.getRequestDispatcher(formJsp).forward(request, response);
    }

    private String issueNewOtp(HttpSession session) {
        long now = System.currentTimeMillis();
        String otp = String.format("%06d", new SecureRandom().nextInt(1_000_000));
        session.setAttribute("REG_OTP_CODE", otp);
        session.setAttribute("REG_OTP_EXPIRE_AT", now + OTP_TTL_MS);
        session.setAttribute("REG_OTP_SENT_AT", now);
        session.setAttribute("REG_OTP_TRIES", 0);
        return otp;
    }

    private void prepareOtpViewAttributes(HttpServletRequest request, HttpSession session, User pendingUser) {
        long now = System.currentTimeMillis();
        Long lastSent = (Long) session.getAttribute("REG_OTP_SENT_AT");
        long cooldownSec = 0;
        if (lastSent != null && (now - lastSent) < OTP_COOLDOWN_MS) {
            cooldownSec = (OTP_COOLDOWN_MS - (now - lastSent)) / 1000;
        }

        String phone = pendingUser.getPhone();
        String maskedPhone = (phone.length() == 10)
                ? phone.substring(0, 4) + "***" + phone.substring(7)
                : phone;

        String role = pendingUser.getRole();
        String backUrl = "/register";
        String roleLabel = "Khách hàng XanhDi";
        if ("DRIVER".equals(role)) {
            backUrl = "/register/driver";
            roleLabel = "Đối tác Tài xế";
        } else if ("OWNER".equals(role)) {
            backUrl = "/register/owner";
            roleLabel = "Đối tác Cho thuê xe";
        }

        request.setAttribute("maskedPhone", maskedPhone);
        request.setAttribute("roleLabel", roleLabel);
        request.setAttribute("roleCode", role);
        request.setAttribute("backUrl", backUrl);
        request.setAttribute("cooldownSec", cooldownSec);
    }

    private void clearPendingSession(HttpSession session) {
        if (session == null) return;
        session.removeAttribute("PENDING_REG_USER");
        session.removeAttribute("REG_OTP_CODE");
        session.removeAttribute("REG_OTP_EXPIRE_AT");
        session.removeAttribute("REG_OTP_SENT_AT");
        session.removeAttribute("REG_OTP_TRIES");
    }

    private String trim(String val) {
        return val == null ? "" : val.trim();
    }
}