package com.datvathuexe.controller;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.PlatformRevenueStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.UserStore;
import com.datvathuexe.util.VoucherStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "OperatorServlet", urlPatterns = {"/operator/dashboard"})
public class OperatorServlet extends HttpServlet {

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
        if (!"OPERATOR".equals(currentUser.getRole()) && !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect(ctx + "/home");
            return;
        }

        // Tự động quét giải ngân 24h trước khi thống kê
        WalletStore.processAllMaturedHolds();

        List<User> allUsers = UserStore.getAll();
        List<User> pendingProfiles = new ArrayList<>();
        for (User u : allUsers) {
            if ("PENDING_APPROVAL".equals(u.getApprovalStatus()) || "PENDING_VERIFY".equals(u.getLicenseStatus())) {
                pendingProfiles.add(u);
            }
        }

        List<RentalOrder> orders = RentalStore.getAllOrders();
        List<RideBooking> rides = RideStore.getAllRides();
        List<DriverProfile> drivers = DriverStore.getAll();

        long grossRental = 0L;
        long feeRental = 0L;
        for (RentalOrder o : orders) {
            if (!"REJECTED".equals(o.getStatus()) && !"CANCELLED".equals(o.getStatus())) {
                grossRental += o.getTotalAmount();
                feeRental += o.getPlatformFee();
            }
        }

        long grossRide = 0L;
        long feeRide = 0L;
        for (RideBooking r : rides) {
            if (!"CANCELLED".equals(r.getStatus()) && !"REJECTED".equals(r.getStatus())) {
                grossRide += r.getTotalFare();
                feeRide += r.getPlatformFee();
            }
        }

        PlatformRevenueStore.RevenueSummary revSummary = PlatformRevenueStore.getSummary();

        request.setAttribute("allUsers", allUsers);
        request.setAttribute("pendingProfiles", pendingProfiles);
        request.setAttribute("drivers", drivers);
        request.setAttribute("vouchers", VoucherStore.getAll());
        request.setAttribute("ordersCount", orders.size());
        request.setAttribute("ridesCount", rides.size());
        request.setAttribute("grossRevenue", grossRental + grossRide);
        request.setAttribute("platformFeeIncome", feeRental + feeRide);
        request.setAttribute("totalSystemEscrow", WalletStore.getTotalSystemEscrow());
        request.setAttribute("revSummary", revSummary);
        request.setAttribute("revenueLedger", PlatformRevenueStore.getRecentLedger(20));

        request.getRequestDispatcher("/WEB-INF/views/operator/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null || (!"OPERATOR".equals(currentUser.getRole()) && !"ADMIN".equals(currentUser.getRole()))) {
            response.sendRedirect(ctx + "/admin/login");
            return;
        }

        String action = trim(request.getParameter("action"));

        // 0. Quét giải ngân 24h / Test qua 24h
        if ("settle24hNow".equals(action)) {
            int settled = WalletStore.processAllMaturedHolds();
            response.sendRedirect(ctx + "/operator/dashboard?msg=settled&count=" + settled);
            return;
        }
        if ("demoFastForward24h".equals(action)) {
            int settled = WalletStore.fastForwardAll24hForDemo();
            response.sendRedirect(ctx + "/operator/dashboard?msg=demo_settled&count=" + settled);
            return;
        }

        // 1. Duyệt hồ sơ & xác minh GPLX
        if ("verifyUser".equals(action)) {
            int targetId = parseInt(request.getParameter("userId"), -1);
            String decision = trim(request.getParameter("decision"));
            for (User u : UserStore.getAll()) {
                if (u.getId() == targetId) {
                    if ("APPROVE".equals(decision)) {
                        if ("PENDING_APPROVAL".equals(u.getApprovalStatus())) {
                            u.setApprovalStatus("APPROVED");
                        }
                        if ("PENDING_VERIFY".equals(u.getLicenseStatus())
                                || (u.getLicenseNumber() != null && !u.getLicenseNumber().isEmpty())) {
                            u.setLicenseStatus("VERIFIED");
                        }
                        UserStore.save(u);
                        syncSessionIfSameUser(session, u);
                        NotificationStore.push(
                                u.getId(),
                                "Hồ sơ & GPLX đã được Vận hành xác minh",
                                "Hồ sơ của bạn đã được xác minh thành công trên XanhDi.",
                                "/customer/profile"
                        );
                    } else if ("REJECT".equals(decision)) {
                        if ("PENDING_APPROVAL".equals(u.getApprovalStatus())) {
                            u.setApprovalStatus("REJECTED");
                        }
                        if ("PENDING_VERIFY".equals(u.getLicenseStatus())) {
                            u.setLicenseStatus("REJECTED");
                        }
                        UserStore.save(u);
                        syncSessionIfSameUser(session, u);
                        NotificationStore.push(
                                u.getId(),
                                "Hồ sơ / GPLX cần bổ sung thông tin",
                                "Bộ phận vận hành ghi nhận hồ sơ hoặc GPLX chưa khớp. Vui lòng cập nhật lại tại mục Hồ sơ & GPLX.",
                                "/customer/profile"
                        );
                    }
                    break;
                }
            }
            response.sendRedirect(ctx + "/operator/dashboard?msg=verified");
            return;
        }

        // 2. Tạo / Cập nhật Voucher khuyến mãi (thuộc quyền Admin Vận hành)
        if ("addVoucher".equals(action)) {
            String code = trim(request.getParameter("code")).toUpperCase();
            String title = trim(request.getParameter("title"));
            String channel = trim(request.getParameter("paymentChannel"));
            String type = trim(request.getParameter("discountType"));
            long val = parseLong(request.getParameter("discountValue"), 0L);
            long maxDisc = parseLong(request.getParameter("maxDiscount"), val);
            long minOrder = parseLong(request.getParameter("minOrderAmount"), 0L);

            if (!code.isEmpty() && !title.isEmpty() && val > 0) {
                String sql = "INSERT INTO vouchers (code, title, payment_channel, discount_type, discount_value, max_discount, min_order_amount, description, active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1) "
                        + "ON DUPLICATE KEY UPDATE title=VALUES(title), payment_channel=VALUES(payment_channel), discount_type=VALUES(discount_type), discount_value=VALUES(discount_value), max_discount=VALUES(max_discount), min_order_amount=VALUES(min_order_amount), description=VALUES(description), active=1";
                try (Connection conn = DBConnection.getConnection();
                     PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, code);
                    ps.setString(2, title);
                    ps.setString(3, channel);
                    ps.setString(4, type);
                    ps.setLong(5, val);
                    ps.setLong(6, maxDisc);
                    ps.setLong(7, minOrder);
                    ps.setString(8, title);
                    ps.executeUpdate();
                } catch (Exception ignored) {
                }
            }
            response.sendRedirect(ctx + "/operator/dashboard?msg=voucher_saved");
            return;
        }

        // 3. Tắt Voucher đang chạy
        if ("disableVoucher".equals(action)) {
            String code = trim(request.getParameter("code"));
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement("UPDATE vouchers SET active = 0 WHERE code = ?")) {
                ps.setString(1, code);
                ps.executeUpdate();
            } catch (Exception ignored) {
            }
            response.sendRedirect(ctx + "/operator/dashboard?msg=voucher_disabled");
            return;
        }

        // 4. Gửi thông báo toàn sàn (Broadcast)
        if ("sendBroadcast".equals(action)) {
            String targetGroup = trim(request.getParameter("targetGroup"));
            String title = trim(request.getParameter("title"));
            String message = trim(request.getParameter("message"));
            if (!title.isEmpty() && !message.isEmpty()) {
                for (User u : UserStore.getAll()) {
                    boolean match = "ALL".equals(targetGroup)
                            || ("CUSTOMERS".equals(targetGroup) && "CUSTOMER".equals(u.getRole()))
                            || ("DRIVERS".equals(targetGroup) && "DRIVER".equals(u.getRole()))
                            || ("OWNERS".equals(targetGroup) && "OWNER".equals(u.getRole()));
                    if (match) {
                        NotificationStore.push(u.getId(), title, message, "/home");
                    }
                }
            }
            response.sendRedirect(ctx + "/operator/dashboard?msg=notified");
            return;
        }

        response.sendRedirect(ctx + "/operator/dashboard");
    }

    private void syncSessionIfSameUser(HttpSession session, User updated) {
        if (session == null || updated == null) return;
        User logged = (User) session.getAttribute("currentUser");
        if (logged != null && logged.getId() == updated.getId()) {
            session.setAttribute("currentUser", updated);
        }
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return def; }
    }

    private long parseLong(String s, long def) {
        try { return Long.parseLong(s.trim()); } catch (Exception e) { return def; }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}