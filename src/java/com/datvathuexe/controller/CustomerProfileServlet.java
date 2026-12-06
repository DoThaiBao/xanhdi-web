package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.UserStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.regex.Pattern;

@WebServlet(name = "CustomerProfileServlet", urlPatterns = {"/customer/profile"})
public class CustomerProfileServlet extends HttpServlet {

    private static final Pattern CCCD_PATTERN = Pattern.compile("^[0-9]{12}$");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        request.setAttribute("profileUser", user);
        request.getRequestDispatcher("/WEB-INF/views/customer/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(ctx + "/login");
            return;
        }

        String fullName = trim(request.getParameter("fullName"));
        String email = trim(request.getParameter("email"));
        String idNumber = trim(request.getParameter("idNumber"));
        String licenseNumber = trim(request.getParameter("licenseNumber"));
        String licenseClass = trim(request.getParameter("licenseClass"));
        String licenseExpiry = trim(request.getParameter("licenseExpiry"));
        String operatingArea = trim(request.getParameter("operatingArea"));

        String error = null;
        if (fullName.length() < 2) {
            error = "Họ và tên cần có ít nhất 2 ký tự.";
        } else if (!idNumber.isEmpty() && !CCCD_PATTERN.matcher(idNumber).matches()) {
            error = "Số CCCD cần gồm đúng 12 chữ số.";
        } else if (!licenseNumber.isEmpty() && licenseNumber.length() < 6) {
            error = "Số Giấy phép lái xe không hợp lệ.";
        } else if (!licenseNumber.isEmpty() && licenseClass.isEmpty()) {
            error = "Vui lòng chọn hạng Giấy phép lái xe (B1, B2, C1, D1, D2...).";
        }

        if (error != null) {
            request.setAttribute("profileError", error);
            request.setAttribute("profileUser", user);
            request.getRequestDispatcher("/WEB-INF/views/customer/profile.jsp").forward(request, response);
            return;
        }

        boolean gplxChanged = !licenseNumber.equals(trim(user.getLicenseNumber()))
                || !licenseClass.equals(trim(user.getLicenseClass()))
                || !idNumber.equals(trim(user.getIdNumber()));

        user.setFullName(fullName);
        user.setEmail(email);
        user.setIdNumber(idNumber);
        user.setLicenseNumber(licenseNumber);
        user.setLicenseClass(licenseClass);
        user.setLicenseExpiry(licenseExpiry);
        if (!operatingArea.isEmpty()) {
            user.setOperatingArea(operatingArea);
        }

        if (!licenseNumber.isEmpty() && (gplxChanged || "UNVERIFIED".equals(user.getLicenseStatus()) || "REJECTED".equals(user.getLicenseStatus()))) {
            user.setLicenseStatus("PENDING_VERIFY");
            NotificationStore.push(
                    user.getId(),
                    "Đã gửi hồ sơ GPLX chờ xác minh",
                    "GPLX hạng " + licenseClass + " (số " + licenseNumber + ") đã được chuyển tới bộ phận vận hành XanhDi thẩm định.",
                    "/customer/profile"
            );
        }

        UserStore.save(user);
        session.setAttribute("currentUser", user);
        response.sendRedirect(ctx + "/customer/profile?saved=1");
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}