package com.datvathuexe.controller;

import com.datvathuexe.model.DriverProfile;
import com.datvathuexe.model.RentalOrder;
import com.datvathuexe.model.RideBooking;
import com.datvathuexe.model.User;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.DriverStore;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.UserStore;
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
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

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

        List<User> allUsers = UserStore.getAll();
        List<User> pendingProfiles = new ArrayList<>();
        int activePartnersCount = 0;
        
        if (allUsers != null) {
            for (User u : allUsers) {
                if ("PENDING_APPROVAL".equals(u.getApprovalStatus()) || "PENDING_VERIFY".equals(u.getLicenseStatus())) {
                    pendingProfiles.add(u);
                }
                if (("DRIVER".equals(u.getRole()) || "OWNER".equals(u.getRole()))
                        && "APPROVED".equals(u.getApprovalStatus())) {
                    activePartnersCount++;
                }
            }
        }

        List<RentalOrder> orders = RentalStore.getAllOrders();
        List<RideBooking> rides = RideStore.getAllRides();
        List<DriverProfile> drivers = DriverStore.getAll();

        // Tính toán doanh thu (tránh lỗi null)
        long grossRental = 0L;
        long feeRental = 0L;
        if (orders != null) {
            for (RentalOrder o : orders) {
                if (!"REJECTED".equals(o.getStatus()) && !"CANCELLED".equals(o.getStatus())) {
                    grossRental += o.getTotalAmount();
                    feeRental += o.getPlatformFee();
                }
            }
        }

        long grossRide = 0L;
        long feeRide = 0L;
        if (rides != null) {
            for (RideBooking r : rides) {
                if (!"CANCELLED".equals(r.getStatus()) && !"REJECTED".equals(r.getStatus())) {
                    grossRide += r.getTotalFare();
                    feeRide += r.getPlatformFee();
                }
            }
        }

        // Đọc trực tiếp bảng vouchers
        // SỬA LỖI TẠI ĐÂY: Thêm <Map<String, Object>>
        List<Map<String, Object>> voucherList = new ArrayList<>();
        String vSql = "SELECT code, title, payment_channel, discount_type, discount_value, max_discount, min_order_amount, active "
                    + "FROM vouchers ORDER BY active DESC, code ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(vSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("code", rs.getString("code"));
                row.put("title", rs.getString("title"));
                row.put("paymentChannel", rs.getString("payment_channel"));
                row.put("discountType", rs.getString("discount_type"));
                row.put("discountValue", rs.getLong("discount_value"));
                row.put("maxDiscount", rs.getLong("max_discount"));
                row.put("minOrderAmount", rs.getLong("min_order_amount"));
                row.put("active", rs.getInt("active") == 1);
                voucherList.add(row);
            }
        } catch (Exception ignored) {
        }

        request.setAttribute("pendingProfiles", pendingProfiles);
        request.setAttribute("activePartnersCount", activePartnersCount);
        request.setAttribute("driversCount", drivers != null ? drivers.size() : 0);
        request.setAttribute("vouchers", voucherList);
        request.setAttribute("ordersCount", orders != null ? orders.size() : 0);
        request.setAttribute("ridesCount", rides != null ? rides.size() : 0);
        
        // Bổ sung các biến bị thiếu để JSP không bị lỗi
        request.setAttribute("grossRevenue", grossRental + grossRide);
        request.setAttribute("platformFeeIncome", feeRental + feeRide);
        request.setAttribute("totalSystemEscrow", WalletStore.getTotalSystemEscrow());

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

        // 1. Kiểm duyệt hồ sơ & xác minh GPLX đối tác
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
                        response.sendRedirect(ctx + "/operator/dashboard?msg=verified");
                        return;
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
                        response.sendRedirect(ctx + "/operator/dashboard?msg=rejected");
                        return;
                    }
                    break;
                }
            }
            response.sendRedirect(ctx + "/operator/dashboard");
            return;
        }

        // 2. Tạo / Cập nhật Voucher khuyến mãi vận hành
        if ("addVoucher".equals(action)) {
            String code = trim(request.getParameter("code")).toUpperCase();
            String title = trim(request.getParameter("title"));
            String channel = trim(request.getParameter("paymentChannel"));
            String type = trim(request.getParameter("discountType"));
            long val = parseLong(request.getParameter("discountValue"), 0L);
            long rawMax = parseLong(request.getParameter("maxDiscount"), 0L);
            long maxDisc = (rawMax > 0L) ? rawMax : val;
            long minOrder = parseLong(request.getParameter("minOrderAmount"), 0L);

            if (!code.isEmpty() && !title.isEmpty() && val > 0) {
                String sql = "INSERT INTO vouchers (code, title, payment_channel, discount_type, discount_value, max_discount, min_order_amount, description, active) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1) "
                        + "ON DUPLICATE KEY UPDATE title=VALUES(title), payment_channel=VALUES(payment_channel), discount_type=VALUES(discount_type), discount_value=VALUES(discount_value), max_discount=VALUES(max_discount), min_order_amount=VALUES(min_order_amount), description=VALUES(description), active=1";
                try (Connection conn = DBConnection.getConnection();
                     PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, code);
                    ps.setString(2, title);
                    ps.setString(3, channel.isEmpty() ? "ALL" : channel);
                    ps.setString(4, type.isEmpty() ? "FIXED" : type);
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

        // 4. Phát thông báo vận hành tới nhóm người dùng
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