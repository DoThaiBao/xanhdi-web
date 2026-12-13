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
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Pattern;

@WebServlet(
    name = "LoginServlet",
    urlPatterns = {"/login", "/login/driver", "/login/owner"}
)
public class LoginServlet extends HttpServlet {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^0(3|5|7|8|9)[0-9]{8}$");
    private static final int MAX_LOGIN_FAILS   = 5;
    private static final long LOCK_DURATION_MS = 60_000L;

    private static final class LockState {
        final int fails;
        final long lockedUntil;

        LockState(int fails, long lockedUntil) {
            this.fails = fails;
            this.lockedUntil = lockedUntil;
        }
    }

    private static final ConcurrentHashMap<String, LockState> PHONE_LOCKS = new ConcurrentHashMap<>();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        setNoCacheHeaders(response);

        String path = request.getServletPath();
        String ctx = request.getContextPath();

        // Nếu đã đăng nhập mà bấm lùi (Back) về trang login -> giữ nguyên phiên và đẩy về trang chính của vai trò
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
        setNoCacheHeaders(response);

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

        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            forwardError(request, response, formJsp, phone, DBConnection.DB_OFFLINE_MSG);
            return;
        }

        HttpSession session = request.getSession(true);
        long now = System.currentTimeMillis();

        Long sessionLockedUntil = (Long) session.getAttribute("LOGIN_LOCKED_UNTIL");
        LockState phoneState = phone.isEmpty() ? null : PHONE_LOCKS.get(phone);
        long phoneLockedUntil = (phoneState != null) ? phoneState.lockedUntil : 0L;
        long effectiveLockUntil = Math.max(sessionLockedUntil != null ? sessionLockedUntil : 0L, phoneLockedUntil);

        if (now < effectiveLockUntil) {
            long waitSec = (effectiveLockUntil - now) / 1000 + 1;
            forwardError(request, response, formJsp, phone,
                    "Bạn đã nhập sai quá 5 lần. Vui lòng thử lại sau " + waitSec + " giây.");
            return;
        }

        if (!PHONE_PATTERN.matcher(phone).matches() || password.isEmpty()) {
            int fails = recordLoginFail(session, phone, now);
            forwardError(request, response, formJsp, phone, buildFailMessage(fails));
            return;
        }

        User user = UserStore.findByPhone(phone);
        String hashedInput = UserStore.hashPassword(password);
        String storedHash = (user != null && user.getPasswordHash() != null)
                ? user.getPasswordHash()
                : "0000000000000000000000000000000000000000000000000000000000000000";

        boolean passwordOk = MessageDigest.isEqual(
                hashedInput.getBytes(StandardCharsets.UTF_8),
                storedHash.getBytes(StandardCharsets.UTF_8)
        );

        if (user == null || !passwordOk || !expectedRole.equals(user.getRole())) {
            int fails = recordLoginFail(session, phone, now);
            forwardError(request, response, formJsp, phone, buildFailMessage(fails));
            return;
        }

        if ("REJECTED".equals(user.getApprovalStatus()) || "SUSPENDED".equals(user.getApprovalStatus())) {
            forwardError(request, response, formJsp, phone,
                    "Tài khoản hiện không thể đăng nhập. Vui lòng liên hệ bộ phận hỗ trợ.");
            return;
        }

        session.removeAttribute("LOGIN_FAIL_COUNT");
        session.removeAttribute("LOGIN_LOCKED_UNTIL");
        PHONE_LOCKS.remove(phone);
        try {
            request.changeSessionId();
        } catch (IllegalStateException ignored) {}

        session.setAttribute("currentUser", user);
        redirectByRole(response, request.getContextPath(), user.getRole());
    }

    private int recordLoginFail(HttpSession session, String phone, long now) {
        Integer failsObj = (Integer) session.getAttribute("LOGIN_FAIL_COUNT");
        int sessionFails = (failsObj == null ? 0 : failsObj) + 1;

        int phoneFails = 0;
        if (phone != null && !phone.isEmpty()) {
            LockState updated = PHONE_LOCKS.compute(phone, (k, prev) -> {
                int current = (prev == null || now >= prev.lockedUntil) ? 0 : prev.fails;
                int next = current + 1;
                if (next >= MAX_LOGIN_FAILS) {
                    return new LockState(0, now + LOCK_DURATION_MS);
                }
                return new LockState(next, 0L);
            });
            phoneFails = (updated.lockedUntil > now) ? MAX_LOGIN_FAILS : updated.fails;
        }

        int effectiveFails = Math.max(sessionFails, phoneFails);
        if (effectiveFails >= MAX_LOGIN_FAILS) {
            session.setAttribute("LOGIN_LOCKED_UNTIL", now + LOCK_DURATION_MS);
            session.setAttribute("LOGIN_FAIL_COUNT", 0);
            return MAX_LOGIN_FAILS;
        }

        session.setAttribute("LOGIN_FAIL_COUNT", effectiveFails);
        return effectiveFails;
    }

    private String buildFailMessage(int fails) {
        int remain = MAX_LOGIN_FAILS - fails;
        return (remain > 0)
                ? "Số điện thoại hoặc mật khẩu chưa chính xác. Bạn còn " + remain + " lần thử."
                : "Bạn đã nhập sai quá 5 lần. Tài khoản tạm khóa đăng nhập trong 60 giây.";
    }

    private void forwardError(HttpServletRequest request, HttpServletResponse response,
                              String formJsp, String phone, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("fPhone", phone);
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

    private void setNoCacheHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
    }
}