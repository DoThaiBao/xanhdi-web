package com.datvathuexe.controller;

import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.PlatformRevenueStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.SupportStore;
import com.datvathuexe.util.UserStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "SuperAdminServlet", urlPatterns = {"/admin/dashboard"})
public class SuperAdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String ctx = request.getContextPath();

        if (currentUser == null) {
            response.sendRedirect(ctx + "/admin/login");
            return;
        }
        if (!"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect(ctx + "/home");
            return;
        }

        // Tự động quét & giải ngân các đơn đã đủ 24h trước khi hiển thị báo cáo
        WalletStore.processAllMaturedHolds();

        List<User> allUsers = UserStore.getAll();
        List<RentalOrder> orders = RentalStore.getAllOrders();
        List<RideBooking> rides = RideStore.getAllRides();

        long gmv = 0L;
        long platformFee = 0L;
        long voucherSubsidy = 0L;

        for (RentalOrder o : orders) {
            if (!"REJECTED".equals(o.getStatus()) && !"CANCELLED".equals(o.getStatus())) {
                gmv += o.getTotalAmount();
                platformFee += o.getPlatformFee();
                voucherSubsidy += o.getVoucherDiscount();
            }
        }
        for (RideBooking r : rides) {
            if (!"REJECTED".equals(r.getStatus()) && !"CANCELLED".equals(r.getStatus())) {
                gmv += r.getTotalFare();
                platformFee += r.getPlatformFee();
                voucherSubsidy += r.getVoucherDiscount();
            }
        }

        int staffCount = 0;
        int suspendedCount = 0;
        for (User u : allUsers) {
            if ("OPERATOR".equals(u.getRole()) || "ADMIN".equals(u.getRole()) || "SUPPORT".equals(u.getRole())) {
                staffCount++;
            }
            if ("SUSPENDED".equals(u.getApprovalStatus()) || "REJECTED".equals(u.getApprovalStatus())) {
                suspendedCount++;
            }
        }

        PlatformRevenueStore.RevenueSummary revSummary = PlatformRevenueStore.getSummary();

        request.setAttribute("allUsers", allUsers);
        request.setAttribute("staffCount", staffCount);
        request.setAttribute("suspendedCount", suspendedCount);
        request.setAttribute("ticketsCount", SupportStore.getAllTickets().size());
        request.setAttribute("ordersCount", orders.size());
        request.setAttribute("ridesCount", rides.size());
        request.setAttribute("gmv", gmv);
        request.setAttribute("platformFee", platformFee);
        request.setAttribute("voucherSubsidy", voucherSubsidy);
        request.setAttribute("netRevenue", platformFee - voucherSubsidy);
        request.setAttribute("totalEscrow", WalletStore.getTotalSystemEscrow());
        request.setAttribute("totalFeeDebt", WalletStore.getTotalOwnerFeeDebt());
        request.setAttribute("revSummary", revSummary);
        request.setAttribute("revenueLedger", PlatformRevenueStore.getRecentLedger(25));

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String ctx = request.getContextPath();

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect(ctx + "/admin/login");
            return;
        }

        String action = trim(request.getParameter("action"));

        // 0. Quét giải ngân 24h / Test qua 24h
        if ("settle24hNow".equals(action)) {
            int settled = WalletStore.processAllMaturedHolds();
            response.sendRedirect(ctx + "/admin/dashboard?msg=settled&count=" + settled);
            return;
        }
        if ("demoFastForward24h".equals(action)) {
            int settled = WalletStore.fastForwardAll24hForDemo();
            response.sendRedirect(ctx + "/admin/dashboard?msg=demo_settled&count=" + settled);
            return;
        }

        // 1. Thay đổi vai trò hoặc khóa/mở tài khoản trên toàn hệ thống
        if ("updateUserAccess".equals(action)) {
            int targetId = parseInt(request.getParameter("userId"), -1);
            String newRole = trim(request.getParameter("role"));
            String newStatus = trim(request.getParameter("approvalStatus"));

            if (targetId > 0 && targetId != currentUser.getId()) {
                for (User u : UserStore.getAll()) {
                    if (u.getId() == targetId) {
                        if (!newRole.isEmpty()) u.setRole(newRole);
                        if (!newStatus.isEmpty()) u.setApprovalStatus(newStatus);
                        UserStore.save(u);
                        NotificationStore.push(
                                u.getId(),
                                "Cập nhật quyền hạn tài khoản",
                                "Super Admin đã cập nhật trạng thái tài khoản của bạn thành: " + u.getApprovalStatus() + " (" + u.getRole() + ").",
                                "/home"
                        );
                        break;
                    }
                }
            }
            response.sendRedirect(ctx + "/admin/dashboard?msg=user_updated");
            return;
        }

        // 2. Cấp mới tài khoản nhân viên nội bộ (OPERATOR / ADMIN / SUPPORT) kèm mã số riêng
        if ("createStaff".equals(action)) {
            String staffCode = trim(request.getParameter("staffCode")).toUpperCase();
            String fullName = trim(request.getParameter("fullName"));
            String phone = trim(request.getParameter("phone"));
            String email = trim(request.getParameter("email"));
            String role = trim(request.getParameter("role"));
            String rawPass = trim(request.getParameter("password"));
            if (rawPass.isEmpty()) rawPass = "Xanhdi123";

            if (!staffCode.isEmpty() && !fullName.isEmpty() && !phone.isEmpty() && !UserStore.existsByPhone(phone)) {
                User staff = new User();
                staff.setStaffCode(staffCode);
                staff.setFullName(fullName);
                staff.setPhone(phone);
                staff.setEmail(email);
                staff.setPasswordHash(UserStore.hashPassword(rawPass));
                staff.setRole(role);
                staff.setApprovalStatus("APPROVED");
                staff.setPhoneVerified(true);
                staff.setLicenseStatus("UNVERIFIED");
                staff.setOperatingArea("Toàn quốc");
                UserStore.save(staff);
                response.sendRedirect(ctx + "/admin/dashboard?msg=staff_created");
                return;
            }
            response.sendRedirect(ctx + "/admin/dashboard?msg=staff_error");
            return;
        }

        response.sendRedirect(ctx + "/admin/dashboard");
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }
    private int parseInt(String s, int def) { try { return Integer.parseInt(s.trim()); } catch (Exception e) { return def; } }
}