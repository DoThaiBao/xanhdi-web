package com.datvathuexe.util;

import com.datvathuexe.model.SupportTicket;
import com.datvathuexe.model.User;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicInteger;

public class SupportStore {
    private static final AtomicInteger TICKET_SEQ = new AtomicInteger(100);
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final int MAX_AUTO_ACTIVE_PER_STAFF = 1;

    public static User pickAvailableRandomSupportStaff() {
        String sql = "SELECT u.* FROM users u "
                + "WHERE u.role = 'SUPPORT' AND u.approval_status = 'APPROVED' AND u.is_online = 1 "
                + "AND (SELECT COUNT(*) FROM support_tickets t "
                + "     WHERE t.assigned_staff_id = u.id AND t.status IN ('OPEN', 'IN_PROGRESS')) < ? "
                + "ORDER BY RAND() LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, MAX_AUTO_ACTIVE_PER_STAFF);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User u = new User();
                    u.setId(rs.getInt("id"));
                    u.setStaffCode(rs.getString("staff_code"));
                    u.setFullName(rs.getString("full_name"));
                    u.setPhone(rs.getString("phone"));
                    u.setRole(rs.getString("role"));
                    u.setOnline(true);
                    return u;
                }
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] pickAvailableRandomSupportStaff failed: " + e.getMessage());
        }
        return null;
    }

    public static List<User> getAllSupportStaff() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'SUPPORT' ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setStaffCode(rs.getString("staff_code"));
                u.setFullName(rs.getString("full_name"));
                u.setPhone(rs.getString("phone"));
                u.setApprovalStatus(rs.getString("approval_status"));
                try {
                    u.setOnline(rs.getInt("is_online") == 1);
                } catch (SQLException e) {
                    System.err.println("[SupportStore] getAllSupportStaff: missing is_online column, defaulting to true");
                    u.setOnline(true);
                }
                list.add(u);
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] getAllSupportStaff failed: " + e.getMessage());
        }
        return list;
    }

    public static SupportTicket createChatSession(User customer, String guestName, String guestPhone, String firstNote) {
        User staff = pickAvailableRandomSupportStaff();
        String ticketCode = "XD-SUP-" + (System.currentTimeMillis() % 100000) + TICKET_SEQ.getAndIncrement();

        Integer uid = customer != null ? customer.getId() : null;
        String cName = customer != null ? customer.getFullName()
                : (guestName != null && !guestName.trim().isEmpty() ? guestName.trim() : "Khách vãng lai");
        String cPhone = customer != null ? customer.getPhone()
                : (guestPhone != null ? guestPhone.trim() : "");
        String content = (firstNote != null && !firstNote.trim().isEmpty())
                ? firstNote.trim() : "Khách hàng yêu cầu kết nối trò chuyện trực tiếp với nhân viên CSKH.";

        boolean hasStaff = (staff != null);
        String initialStatus = hasStaff ? "OPEN" : "WAITING";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String sql = "INSERT INTO support_tickets (ticket_code, user_id, customer_name, customer_phone, assigned_staff_id, assigned_staff_code, assigned_staff_name, category, subject, content, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'LIVE_CHAT', ?, ?, ?)";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, ticketCode);
                if (uid != null) ps.setInt(2, uid); else ps.setNull(2, Types.INTEGER);
                ps.setString(3, cName);
                ps.setString(4, cPhone);
                if (hasStaff) {
                    ps.setInt(5, staff.getId());
                    ps.setString(6, staff.getStaffCode());
                    ps.setString(7, staff.getFullName());
                } else {
                    ps.setNull(5, Types.INTEGER);
                    ps.setNull(6, Types.VARCHAR);
                    ps.setNull(7, Types.VARCHAR);
                }
                ps.setString(8, "Hỗ trợ trực tuyến - " + cName);
                ps.setString(9, content);
                ps.setString(10, initialStatus);
                ps.executeUpdate();
            }

            if (hasStaff) {
                addMessage(conn, ticketCode, "SYSTEM", "Hệ thống",
                        "Đã phân bổ ngẫu nhiên phiên hỗ trợ cho nhân viên " + staff.getFullName() + " (" + staff.getStaffCode() + ").");
                addMessage(conn, ticketCode, "SUPPORT", staff.getFullName(),
                        "Chào " + cName + ", mình là " + staff.getFullName() + " (Mã NV: " + staff.getStaffCode() + ") từ bộ phận CSKH XanhDi. Bạn vui lòng nhắn mã đơn hàng hoặc vấn đề cần hỗ trợ nhé!");
            } else {
                int pos = getQueuePosition(conn, ticketCode);
                addMessage(conn, ticketCode, "SYSTEM", "Hệ thống",
                        "Hiện tại tất cả nhân viên CSKH đang bận hoặc tạm nghỉ. Bạn đang ở vị trí #" + pos
                        + " trong hàng đợi — nhân viên sẽ chủ động tiếp nhận ngay khi có thể!");
            }

            conn.commit();
        } catch (SQLException e) {
            System.err.println("[SupportStore] createChatSession failed: " + e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { /* ignore */ }
            }
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { /* ignore */ }
            }
        }

        if (hasStaff) {
            NotificationStore.push(
                    staff.getId(),
                    "Phiên chat mới #" + ticketCode,
                    "Hệ thống vừa chia ngẫu nhiên khách " + cName + " cho bạn.",
                    "/support/desk?ticket=" + ticketCode
            );
        }

        return findByCode(ticketCode);
    }

    /** Staff chủ động nhận ticket từ hàng đợi — có kiểm tra ngưỡng active + transaction. */
    public static boolean claimWaitingTicket(String ticketCode, User staff) {
        if (ticketCode == null || staff == null || !staff.isOnline()) return false;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // Đếm số phiên active hiện tại của staff
            int activeCount = 0;
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM support_tickets WHERE assigned_staff_id = ? AND status IN ('OPEN','IN_PROGRESS')")) {
                ps.setInt(1, staff.getId());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) activeCount = rs.getInt(1);
                }
            }
            if (activeCount >= MAX_AUTO_ACTIVE_PER_STAFF) {
                conn.rollback();
                return false;
            }

            String sql = "UPDATE support_tickets SET assigned_staff_id = ?, assigned_staff_code = ?, assigned_staff_name = ?, status = 'IN_PROGRESS', updated_at = NOW() "
                    + "WHERE ticket_code = ? AND status = 'WAITING' AND assigned_staff_id IS NULL";
            int rows;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, staff.getId());
                ps.setString(2, staff.getStaffCode());
                ps.setString(3, staff.getFullName());
                ps.setString(4, ticketCode.trim());
                rows = ps.executeUpdate();
            }

            if (rows == 1) {
                addMessage(conn, ticketCode, "SYSTEM", "Hệ thống",
                        "Nhân viên " + staff.getFullName() + " (" + staff.getStaffCode() + ") đã tiếp nhận phiên hỗ trợ của bạn từ hàng đợi.");
                addMessage(conn, ticketCode, "SUPPORT", staff.getFullName(),
                        "Chào bạn, mình là " + staff.getFullName() + " (" + staff.getStaffCode() + "). Cảm ơn bạn đã chờ, mình có thể hỗ trợ gì cho bạn ngay bây giờ?");
                conn.commit();
                return true;
            }
            conn.rollback();
        } catch (SQLException e) {
            System.err.println("[SupportStore] claimWaitingTicket failed: " + e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { /* ignore */ }
            }
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { /* ignore */ }
            }
        }
        return false;
    }

    /** Staff kết thúc phiên — chỉ được đóng ticket do chính mình phụ trách. */
    public static boolean closeSessionByStaff(String ticketCode, User staff) {
        if (ticketCode == null || staff == null) return false;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String sql = "UPDATE support_tickets SET status = 'CLOSED', updated_at = NOW() "
                    + "WHERE ticket_code = ? AND assigned_staff_id = ? AND status <> 'CLOSED'";
            int rows;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, ticketCode.trim());
                ps.setInt(2, staff.getId());
                rows = ps.executeUpdate();
            }

            if (rows > 0) {
                addMessage(conn, ticketCode, "SYSTEM", "Hệ thống",
                        "Nhân viên " + staff.getFullName() + " (" + staff.getStaffCode() + ") đã kết thúc phiên hỗ trợ. Cảm ơn bạn đã đồng hành cùng XanhDi!");
                conn.commit();
                return true;
            }
            conn.rollback();
        } catch (SQLException e) {
            System.err.println("[SupportStore] closeSessionByStaff failed: " + e.getMessage());
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ex) { /* ignore */ }
            }
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { /* ignore */ }
            }
        }
        return false;
    }

    public static List<SupportTicket> getWaitingQueue() {
        List<SupportTicket> list = new ArrayList<>();
        String sql = "SELECT * FROM support_tickets WHERE status = 'WAITING' ORDER BY created_at ASC, ticket_code ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[SupportStore] getWaitingQueue failed: " + e.getMessage());
        }
        return list;
    }

    /** Overload dùng connection bên ngoài (cho transaction). */
    private static int getQueuePosition(Connection conn, String ticketCode) throws SQLException {
        String sql = "SELECT COUNT(*) FROM support_tickets "
                + "WHERE status = 'WAITING' AND (created_at, ticket_code) <= "
                + "(SELECT created_at, ticket_code FROM support_tickets WHERE ticket_code = ? LIMIT 1)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ticketCode.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return Math.max(1, rs.getInt(1));
            }
        }
        return 1;
    }

    public static int getQueuePosition(String ticketCode) {
        if (ticketCode == null || ticketCode.trim().isEmpty()) return 0;
        try (Connection conn = DBConnection.getConnection()) {
            return getQueuePosition(conn, ticketCode);
        } catch (SQLException e) {
            System.err.println("[SupportStore] getQueuePosition failed: " + e.getMessage());
            return 1;
        }
    }

    /** Overload dùng connection bên ngoài (cho transaction). */
    private static long addMessage(Connection conn, String ticketCode, String senderRole, String senderName, String message) throws SQLException {
        if (ticketCode == null || message == null || message.trim().isEmpty()) return -1;
        String sql = "INSERT INTO support_messages (ticket_code, sender_role, sender_name, message) VALUES (?, ?, ?, ?)";
        long newId = -1;
        try (PreparedStatement ps = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, ticketCode.trim());
            ps.setString(2, senderRole);
            ps.setString(3, senderName);
            ps.setString(4, message.trim());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) newId = keys.getLong(1);
            }
        }

        if ("SUPPORT".equals(senderRole)) {
            try (PreparedStatement ups = conn.prepareStatement(
                    "UPDATE support_tickets SET staff_reply = ?, status = CASE WHEN status = 'OPEN' THEN 'IN_PROGRESS' ELSE status END, updated_at = NOW() WHERE ticket_code = ?")) {
                ups.setString(1, message.trim());
                ups.setString(2, ticketCode.trim());
                ups.executeUpdate();
            }
        } else {
            try (PreparedStatement ups = conn.prepareStatement(
                    "UPDATE support_tickets SET updated_at = NOW() WHERE ticket_code = ?")) {
                ups.setString(1, ticketCode.trim());
                ups.executeUpdate();
            }
        }
        return newId;
    }

    /** API công khai: tự mở connection. */
    public static long addMessage(String ticketCode, String senderRole, String senderName, String message) {
        if (ticketCode == null || message == null || message.trim().isEmpty()) return -1;
        try (Connection conn = DBConnection.getConnection()) {
            return addMessage(conn, ticketCode, senderRole, senderName, message);
        } catch (SQLException e) {
            System.err.println("[SupportStore] addMessage failed: " + e.getMessage());
            return -1;
        }
    }

    // SỬA LỖI CHÍNH: List<Map<String, Object>>
    public static List<Map<String, Object>> getMessages(String ticketCode, long afterId) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, sender_role, sender_name, message, created_at FROM support_messages WHERE ticket_code = ? AND id > ? ORDER BY id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ticketCode);
            ps.setLong(2, afterId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> m = new HashMap<>();
                    m.put("id", rs.getLong("id"));
                    m.put("senderRole", rs.getString("sender_role"));
                    m.put("senderName", rs.getString("sender_name"));
                    m.put("message", rs.getString("message"));
                    m.put("createdAt", rs.getTimestamp("created_at") != null
                            ? rs.getTimestamp("created_at").toLocalDateTime().format(FMT) : "");
                    list.add(m);
                }
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] getMessages failed: " + e.getMessage());
        }
        return list;
    }

    public static void updateStatus(String ticketCode, String status) {
        String sql = "UPDATE support_tickets SET status = ?, updated_at = NOW() WHERE ticket_code = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, ticketCode);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[SupportStore] updateStatus failed: " + e.getMessage());
        }
    }

    public static SupportTicket findByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        String sql = "SELECT * FROM support_tickets WHERE ticket_code = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] findByCode failed: " + e.getMessage());
        }
        return null;
    }

    public static List<SupportTicket> findByStaffId(int staffId) {
        List<SupportTicket> list = new ArrayList<>();
        String sql = "SELECT * FROM support_tickets WHERE assigned_staff_id = ? ORDER BY updated_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, staffId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] findByStaffId failed: " + e.getMessage());
        }
        return list;
    }

    public static List<SupportTicket> getAllTickets() {
        List<SupportTicket> list = new ArrayList<>();
        String sql = "SELECT * FROM support_tickets ORDER BY updated_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            System.err.println("[SupportStore] getAllTickets failed: " + e.getMessage());
        }
        return list;
    }

    public static Map<String, Object> getStaffStats(int staffId) {
        Map<String, Object> stats = new HashMap<>();
        int totalConnections = 0;
        int resolvedCount = 0;
        int openCount = 0;
        int monthCount = 0;
        int quarterCount = 0;
        int totalReplies = 0;
        long todayMinutes = 0;
        long monthMinutes = 0;
        int activeDaysInMonth = 0;

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) AS total, "
                    + "SUM(CASE WHEN status IN ('RESOLVED','CLOSED') THEN 1 ELSE 0 END) AS resolved, "
                    + "SUM(CASE WHEN status IN ('OPEN','IN_PROGRESS') THEN 1 ELSE 0 END) AS opened "
                    + "FROM support_tickets WHERE assigned_staff_id = ?")) {
                ps.setInt(1, staffId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        totalConnections = rs.getInt("total");
                        resolvedCount = rs.getInt("resolved");
                        openCount = rs.getInt("opened");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT "
                    + "SUM(CASE WHEN YEAR(created_at)=YEAR(CURDATE()) AND MONTH(created_at)=MONTH(CURDATE()) THEN 1 ELSE 0 END) AS month_cnt, "
                    + "SUM(CASE WHEN YEAR(created_at)=YEAR(CURDATE()) AND QUARTER(created_at)=QUARTER(CURDATE()) THEN 1 ELSE 0 END) AS quarter_cnt "
                    + "FROM support_tickets WHERE assigned_staff_id = ?")) {
                ps.setInt(1, staffId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        monthCount = rs.getInt("month_cnt");
                        quarterCount = rs.getInt("quarter_cnt");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COALESCE(SUM(GREATEST(5, TIMESTAMPDIFF(MINUTE, created_at, updated_at))), 0) AS mins "
                    + "FROM support_tickets WHERE assigned_staff_id = ? AND DATE(updated_at) = CURDATE()")) {
                ps.setInt(1, staffId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) todayMinutes = rs.getLong("mins");
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COALESCE(SUM(GREATEST(5, TIMESTAMPDIFF(MINUTE, created_at, updated_at))), 0) AS mins, "
                    + "COUNT(DISTINCT DATE(updated_at)) AS active_days "
                    + "FROM support_tickets WHERE assigned_staff_id = ? "
                    + "AND YEAR(updated_at)=YEAR(CURDATE()) AND MONTH(updated_at)=MONTH(CURDATE())")) {
                ps.setInt(1, staffId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        monthMinutes = rs.getLong("mins");
                        activeDaysInMonth = rs.getInt("active_days");
                    }
                }
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT COUNT(*) FROM support_messages m "
                    + "JOIN support_tickets t ON m.ticket_code = t.ticket_code "
                    + "WHERE t.assigned_staff_id = ? AND m.sender_role = 'SUPPORT'")) {
                ps.setInt(1, staffId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) totalReplies = rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[SupportStore] getStaffStats failed: " + e.getMessage());
        }

        double todayHours = Math.round((todayMinutes / 60.0) * 10.0) / 10.0;
        double avgDailyHours = activeDaysInMonth > 0
                ? Math.round(((monthMinutes / 60.0) / activeDaysInMonth) * 10.0) / 10.0
                : 0.0;
        int resolutionRate = totalConnections > 0 ? (int) Math.round((resolvedCount * 100.0) / totalConnections) : 0;

        int monthlyTarget = 30;
        String kpiStatus;
        String kpiBadgeClass;
        String kpiAdvice;

        if (totalConnections == 0) {
            kpiStatus = "Chưa có dữ liệu";
            kpiBadgeClass = "bg-secondary-subtle text-secondary";
            kpiAdvice = "Chưa tiếp nhận phiên hỗ trợ nào trong kỳ này.";
        } else if (monthCount >= monthlyTarget && resolutionRate >= 85) {
            kpiStatus = "KPI Xuất sắc";
            kpiBadgeClass = "bg-success text-white";
            kpiAdvice = "Vượt chỉ tiêu tháng và tỷ lệ giải quyết rất cao.";
        } else if (resolutionRate >= 75) {
            kpiStatus = "KPI Ổn định (Đạt)";
            kpiBadgeClass = "bg-success-subtle text-success";
            kpiAdvice = "Tỷ lệ xử lý tốt (" + resolutionRate + "%). Duy trì nhịp hỗ trợ để đạt " + monthlyTarget + " phiên/tháng.";
        } else {
            kpiStatus = "Cần cải thiện KPI";
            kpiBadgeClass = "bg-warning-subtle text-warning-emphasis";
            kpiAdvice = "Còn " + openCount + " phiên đang mở. Hãy phản hồi và kết thúc phiên sau khi giải quyết xong.";
        }

        stats.put("totalConnections", totalConnections);
        stats.put("resolvedCount", resolvedCount);
        stats.put("openCount", openCount);
        stats.put("monthCount", monthCount);
        stats.put("quarterCount", quarterCount);
        stats.put("totalReplies", totalReplies);
        stats.put("todayMinutes", todayMinutes);
        stats.put("todayHours", todayHours);
        stats.put("avgDailyHours", avgDailyHours);
        stats.put("activeDaysInMonth", activeDaysInMonth);
        stats.put("resolutionRate", resolutionRate);
        stats.put("monthlyTarget", monthlyTarget);
        stats.put("kpiStatus", kpiStatus);
        stats.put("kpiBadgeClass", kpiBadgeClass);
        stats.put("kpiAdvice", kpiAdvice);
        return stats;
    }

    private static SupportTicket mapRow(ResultSet rs) throws SQLException {
        SupportTicket t = new SupportTicket();
        t.setTicketCode(rs.getString("ticket_code"));
        int uid = rs.getInt("user_id");
        t.setUserId(rs.wasNull() ? null : uid);
        t.setCustomerName(rs.getString("customer_name"));
        t.setCustomerPhone(rs.getString("customer_phone"));
        int sid = rs.getInt("assigned_staff_id");
        t.setAssignedStaffId(rs.wasNull() ? null : sid);
        t.setAssignedStaffCode(rs.getString("assigned_staff_code"));
        t.setAssignedStaffName(rs.getString("assigned_staff_name"));
        t.setReferenceCode(rs.getString("reference_code"));
        t.setCategory(rs.getString("category"));
        t.setSubject(rs.getString("subject"));
        t.setContent(rs.getString("content"));
        t.setStatus(rs.getString("status"));
        t.setStaffReply(rs.getString("staff_reply"));
        if (rs.getTimestamp("created_at") != null) {
            t.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime().format(FMT));
        }
        if (rs.getTimestamp("updated_at") != null) {
            t.setUpdatedAt(rs.getTimestamp("updated_at").toLocalDateTime().format(FMT));
        }
        return t;
    }
}