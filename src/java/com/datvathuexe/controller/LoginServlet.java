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
import java.util.regex.Pattern;

@WebServlet(
    name = "LoginServlet",
    urlPatterns = {"/login", "/login/driver", "/login/owner"}
)
public class LoginServlet extends HttpServlet {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^0(3|5|7|8|9)[0-9]{8}$");
    private static final int MAX_LOGIN_FAILS   = 5;
    private static final long LOCK_DURATION_MS = 60_000L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser != null) {
            redirectByRole(response, ctx, currentUser.getRole());
            return;
        }

        if ("/login".equals(path)) {
            String roleParam = request.getParameter("role");
            if ("DRIVER".equalsIgnoreCase(roleParam)) {
                response.sendRedirect(ctx + "/login/driver");
                return;
            }
            if ("OWNER".equalsIgnoreCase(roleParam)) {
                response.sendRedirect(ctx + "/login/owner");
                return;
            }
            checkDbBeforeShow(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/login-customer.jsp").forward(request, response);
            return;
        }

        if ("/login/driver".equals(path)) {
            checkDbBeforeShow(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/login-driver.jsp").forward(request, response);
            return;
        }

        if ("/login/owner".equals(path)) {
            checkDbBeforeShow(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/login-owner.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        if ("/login/driver".equals(path)) {
            handleLogin(request, response, "DRIVER", "/WEB-INF/views/auth/login-driver.jsp");
        } else if ("/login/owner".equals(path)) {
            handleLogin(request, response, "OWNER", "/WEB-INF/views/auth/login-owner.jsp");
        } else {
            handleLogin(request, response, "CUSTOMER", "/WEB-INF/views/auth/login-customer.jsp");
        }
    }

    private void checkDbBeforeShow(HttpServletRequest request) {
        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            request.setAttribute("error", DBConnection.DB_OFFLINE_MSG);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response,
                             String expectedRole, String formJsp) throws ServletException, IOException {
        String phone    = request.getParameter("phone") == null ? "" : request.getParameter("phone").trim();
        String password = request.getParameter("password") == null ? "" : request.getParameter("password");

        // Kiểm tra kết nối CSDL trước tiên — không báo sai mật khẩu khi mất kết nối server
        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            forwardError(request, response, formJsp, phone, DBConnection.DB_OFFLINE_MSG, null, null);
            return;
        }

        HttpSession session = request.getSession(true);
        Long lockedUntil = (Long) session.getAttribute("LOGIN_LOCKED_UNTIL");
        long now = System.currentTimeMillis();

        if (lockedUntil != null && now < lockedUntil) {
            long waitSec = (lockedUntil - now) / 1000 + 1;
            forwardError(request, response, formJsp, phone,
                    "Bạn đã nhập sai quá 5 lần. Vui lòng thử lại sau " + waitSec + " giây.", null, null);
            return;
        }

        if (!PHONE_PATTERN.matcher(phone).matches() || password.isEmpty()) {
            forwardError(request, response, formJsp, phone,
                    "Vui lòng nhập số điện thoại hợp lệ (10 chữ số) và mật khẩu.", null, null);
            return;
        }

        User user = UserStore.findByPhone(phone);
        String hashedInput = UserStore.hashPassword(password);
        if (user == null || !hashedInput.equals(user.getPasswordHash())) {
            int fails = recordLoginFail(session, now);
            int remain = MAX_LOGIN_FAILS - fails;
            String msg = (remain > 0)
                    ? "Số điện thoại hoặc mật khẩu chưa chính xác. Bạn còn " + remain + " lần thử."
                    : "Bạn đã nhập sai quá 5 lần. Tài khoản tạm khóa đăng nhập trong 60 giây.";
            forwardError(request, response, formJsp, phone, msg, null, null);
            return;
        }

        if (!expectedRole.equals(user.getRole())) {
            String correctPortalUrl = getLoginPathByRole(user.getRole());
            String correctPortalLabel = getRoleDisplayName(user.getRole());
            forwardError(request, response, formJsp, phone,
                    "Số điện thoại này thuộc tài khoản " + correctPortalLabel + ". Vui lòng đăng nhập tại đúng cổng dành cho vai trò của bạn.",
                    correctPortalUrl, "Chuyển sang cổng " + correctPortalLabel);
            return;
        }

        if ("REJECTED".equals(user.getApprovalStatus()) || "SUSPENDED".equals(user.getApprovalStatus())) {
            forwardError(request, response, formJsp, phone,
                    "Tài khoản của bạn hiện đang bị khóa hoặc chưa được phê duyệt. Vui lòng liên hệ đội ngũ hỗ trợ.",
                    null, null);
            return;
        }

        session.removeAttribute("LOGIN_FAIL_COUNT");
        session.removeAttribute("LOGIN_LOCKED_UNTIL");
        session.setAttribute("currentUser", user);

        redirectByRole(response, request.getContextPath(), user.getRole());
    }

    private int recordLoginFail(HttpSession session, long now) {
        Integer failsObj = (Integer) session.getAttribute("LOGIN_FAIL_COUNT");
        int fails = (failsObj == null ? 0 : failsObj) + 1;
        if (fails >= MAX_LOGIN_FAILS) {
            session.setAttribute("LOGIN_LOCKED_UNTIL", now + LOCK_DURATION_MS);
            session.setAttribute("LOGIN_FAIL_COUNT", 0);
            return MAX_LOGIN_FAILS;
        }
        session.setAttribute("LOGIN_FAIL_COUNT", fails);
        return fails;
    }

    private void forwardError(HttpServletRequest request, HttpServletResponse response,
                              String formJsp, String phone, String error,
                              String redirectPortalUrl, String redirectPortalLabel)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("fPhone", phone);
        request.setAttribute("redirectPortalUrl", redirectPortalUrl);
        request.setAttribute("redirectPortalLabel", redirectPortalLabel);
        request.getRequestDispatcher(formJsp).forward(request, response);
    }

    private void redirectByRole(HttpServletResponse response, String ctx, String role) throws IOException {
        if ("DRIVER".equals(role)) {
            response.sendRedirect(ctx + "/driver/waiting-rides");
        } else if ("OWNER".equals(role)) {
            response.sendRedirect(ctx + "/owner/dashboard");
        } else if ("OPERATOR".equals(role)) {
            response.sendRedirect(ctx + "/operator/dashboard");
        } else if ("ADMIN".equals(role)) {
            response.sendRedirect(ctx + "/admin/dashboard");
        } else if ("SUPPORT".equals(role)) {
            response.sendRedirect(ctx + "/support/desk");
        } else {
            response.sendRedirect(ctx + "/home");
        }
    }

    private String getLoginPathByRole(String role) {
        if ("DRIVER".equals(role)) return "/login/driver";
        if ("OWNER".equals(role)) return "/login/owner";
        if ("OPERATOR".equals(role) || "ADMIN".equals(role)) return "/admin/login";
        if ("SUPPORT".equals(role)) return "/support/login";
        return "/login";
    }

    private String getRoleDisplayName(String role) {
        if ("DRIVER".equals(role)) return "Đối tác Tài xế";
        if ("OWNER".equals(role)) return "Đối tác Cho thuê xe";
        if ("OPERATOR".equals(role)) return "Quản trị viên Vận hành";
        if ("ADMIN".equals(role)) return "Super Admin";
        if ("SUPPORT".equals(role)) return "Đội ngũ Hỗ trợ (CSKH)";
        return "Khách hàng";
    }
}