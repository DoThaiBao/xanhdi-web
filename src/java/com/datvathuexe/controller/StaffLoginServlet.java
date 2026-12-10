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

@WebServlet(name = "StaffLoginServlet", urlPatterns = {"/admin/login", "/support/login"})
public class StaffLoginServlet extends HttpServlet {

    private static final String GENERIC_STAFF_ERR = "Thông tin đăng nhập không chính xác.";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if ("/admin/login".equals(path)) {
            if (currentUser != null) {
                if ("OPERATOR".equals(currentUser.getRole())) {
                    response.sendRedirect(ctx + "/operator/dashboard");
                    return;
                }
                if ("ADMIN".equals(currentUser.getRole())) {
                    response.sendRedirect(ctx + "/admin/dashboard");
                    return;
                }
            }
            checkDbBeforeShow(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/admin-login.jsp").forward(request, response);
            return;
        }

        if ("/support/login".equals(path)) {
            if (currentUser != null && "SUPPORT".equals(currentUser.getRole())) {
                response.sendRedirect(ctx + "/support/desk");
                return;
            }
            checkDbBeforeShow(request);
            request.getRequestDispatcher("/WEB-INF/views/auth/support-login.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();
        String ctx = request.getContextPath();

        String staffCode = trim(request.getParameter("staffCode")).toUpperCase();
        String phone = trim(request.getParameter("phone"));
        String password = request.getParameter("password") == null ? "" : request.getParameter("password");

        if ("/admin/login".equals(path)) {
            String adminType = trim(request.getParameter("adminType"));
            if (!"OPERATOR".equals(adminType) && !"ADMIN".equals(adminType)) {
                adminType = "OPERATOR";
            }

            if (!DBConnection.isDatabaseReachable()) {
                request.setAttribute("dbOffline", true);
                forwardAdminError(request, response, adminType, staffCode, phone, DBConnection.DB_OFFLINE_MSG);
                return;
            }

            if (staffCode.isEmpty() || phone.isEmpty() || password.isEmpty()) {
                forwardAdminError(request, response, adminType, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            User user = UserStore.findStaffByCodeAndPhone(staffCode, phone);
            if (user == null
                    || !UserStore.hashPassword(password).equals(user.getPasswordHash())
                    || !adminType.equals(user.getRole())) {
                forwardAdminError(request, response, adminType, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            if ("REJECTED".equals(user.getApprovalStatus()) || "SUSPENDED".equals(user.getApprovalStatus())) {
                forwardAdminError(request, response, adminType, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            HttpSession session = request.getSession(true);
            session.setAttribute("currentUser", user);

            if ("ADMIN".equals(user.getRole())) {
                response.sendRedirect(ctx + "/admin/dashboard");
            } else {
                response.sendRedirect(ctx + "/operator/dashboard");
            }
            return;
        }

        if ("/support/login".equals(path)) {
            if (!DBConnection.isDatabaseReachable()) {
                request.setAttribute("dbOffline", true);
                forwardSupportError(request, response, staffCode, phone, DBConnection.DB_OFFLINE_MSG);
                return;
            }

            if (staffCode.isEmpty() || phone.isEmpty() || password.isEmpty()) {
                forwardSupportError(request, response, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            User user = UserStore.findStaffByCodeAndPhone(staffCode, phone);
            if (user == null
                    || !UserStore.hashPassword(password).equals(user.getPasswordHash())
                    || !"SUPPORT".equals(user.getRole())) {
                forwardSupportError(request, response, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            if ("REJECTED".equals(user.getApprovalStatus()) || "SUSPENDED".equals(user.getApprovalStatus())) {
                forwardSupportError(request, response, staffCode, phone, GENERIC_STAFF_ERR);
                return;
            }

            HttpSession session = request.getSession(true);
            session.setAttribute("currentUser", user);
            response.sendRedirect(ctx + "/support/desk");
        }
    }

    private void checkDbBeforeShow(HttpServletRequest request) {
        if (!DBConnection.isDatabaseReachable()) {
            request.setAttribute("dbOffline", true);
            request.setAttribute("error", DBConnection.DB_OFFLINE_MSG);
        }
    }

    private void forwardAdminError(HttpServletRequest request, HttpServletResponse response,
                                   String adminType, String staffCode, String phone, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("selectedAdminType", adminType);
        request.setAttribute("fStaffCode", staffCode);
        request.setAttribute("fPhone", phone);
        request.getRequestDispatcher("/WEB-INF/views/auth/admin-login.jsp").forward(request, response);
    }

    private void forwardSupportError(HttpServletRequest request, HttpServletResponse response,
                                     String staffCode, String phone, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("fStaffCode", staffCode);
        request.setAttribute("fPhone", phone);
        request.getRequestDispatcher("/WEB-INF/views/auth/support-login.jsp").forward(request, response);
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}