package com.datvathuexe.controller;

import com.datvathuexe.model.SupportTicket;
import com.datvathuexe.model.User;
import com.datvathuexe.util.SupportStore;
import com.datvathuexe.util.UserStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet(name = "SupportDeskServlet", urlPatterns = {"/support/desk"})
public class SupportDeskServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String ctx = request.getContextPath();

        if (currentUser == null || (!"SUPPORT".equals(currentUser.getRole()) && !"ADMIN".equals(currentUser.getRole()))) {
            response.sendRedirect(ctx + "/support/login");
            return;
        }

        // Đồng bộ lại trạng thái is_online mới nhất từ MySQL
        User freshUser = UserStore.findByPhone(currentUser.getPhone());
        if (freshUser != null) {
            currentUser.setOnline(freshUser.isOnline());
            session.setAttribute("currentUser", currentUser);
        }

        String scope = request.getParameter("scope");
        boolean viewAll = "all".equals(scope) || "ADMIN".equals(currentUser.getRole());

        List<SupportTicket> tickets = viewAll
                ? SupportStore.getAllTickets()
                : SupportStore.findByStaffId(currentUser.getId());
        List<SupportTicket> waitingQueue = SupportStore.getWaitingQueue();

        String selectedCode = request.getParameter("ticket");
        SupportTicket activeTicket = null;
        if (selectedCode != null && !selectedCode.trim().isEmpty()) {
            activeTicket = SupportStore.findByCode(selectedCode);
        } else if (!tickets.isEmpty()) {
            activeTicket = tickets.get(0);
        }

        request.setAttribute("tickets", tickets);
        request.setAttribute("waitingQueue", waitingQueue);
        request.setAttribute("viewAll", viewAll);
        request.setAttribute("activeTicket", activeTicket);
        request.setAttribute("staffStats", SupportStore.getStaffStats(currentUser.getId()));
        if (activeTicket != null) {
            request.setAttribute("messages", SupportStore.getMessages(activeTicket.getTicketCode(), 0L));
        }

        request.getRequestDispatcher("/WEB-INF/views/support/desk.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String ctx = request.getContextPath();

        if (currentUser == null || (!"SUPPORT".equals(currentUser.getRole()) && !"ADMIN".equals(currentUser.getRole()))) {
            response.sendRedirect(ctx + "/support/login");
            return;
        }

        String action = request.getParameter("action");
        String ticketCode = request.getParameter("ticketCode");
        String scopeParam = "all".equals(request.getParameter("scope")) ? "&scope=all" : "";

        // 1. Bật / Tắt trạng thái Hoạt động (Online / Offline)
        if ("toggleOnline".equals(action)) {
            boolean nextOnline = "1".equals(request.getParameter("online"));
            UserStore.setStaffOnlineStatus(currentUser.getId(), nextOnline);
            currentUser.setOnline(nextOnline);
            session.setAttribute("currentUser", currentUser);
            response.sendRedirect(ctx + "/support/desk?msg=" + (nextOnline ? "online" : "offline") + scopeParam);
            return;
        }

        // 2. Nhân viên CSKH đang hoạt động chủ động chọn khách từ hàng đợi
        if ("claimTicket".equals(action) && ticketCode != null) {
            if (!currentUser.isOnline()) {
                response.sendRedirect(ctx + "/support/desk?msg=must_online" + scopeParam);
                return;
            }
            boolean claimed = SupportStore.claimWaitingTicket(ticketCode, currentUser);
            if (claimed) {
                // Báo ngay qua WebSocket cho khách đang chờ biết nhân viên đã tiếp nhận
                String evt = "{\"event\":\"STAFF_ASSIGNED\""
                        + ",\"staffCode\":\"" + SupportChatEndpoint.esc(currentUser.getStaffCode()) + "\""
                        + ",\"staffName\":\"" + SupportChatEndpoint.esc(currentUser.getFullName()) + "\""
                        + ",\"message\":\"Nhân viên " + SupportChatEndpoint.esc(currentUser.getFullName())
                        + " (" + SupportChatEndpoint.esc(currentUser.getStaffCode()) + ") đã tiếp nhận phiên hỗ trợ của bạn!\"}";
                SupportChatEndpoint.pushEvent(ticketCode, evt);
                response.sendRedirect(ctx + "/support/desk?ticket=" + ticketCode + "&msg=claimed" + scopeParam);
            } else {
                response.sendRedirect(ctx + "/support/desk?msg=already_claimed" + scopeParam);
            }
            return;
        }

        // 3. Kết thúc phiên chat -> Đóng trong MySQL & bắn WebSocket đóng phiên ngay bên khách hàng
        if ("closeTicket".equals(action) && ticketCode != null) {
            boolean closed = SupportStore.closeSessionByStaff(ticketCode, currentUser);
            if (closed) {
                String evt = "{\"event\":\"SESSION_CLOSED\""
                        + ",\"message\":\"Nhân viên " + SupportChatEndpoint.esc(currentUser.getFullName())
                        + " (" + SupportChatEndpoint.esc(currentUser.getStaffCode())
                        + ") đã kết thúc phiên hỗ trợ. Phiên chat đã đóng.\"}";
                SupportChatEndpoint.pushEvent(ticketCode, evt);
            }
            response.sendRedirect(ctx + "/support/desk?ticket=" + ticketCode + "&msg=closed" + scopeParam);
            return;
        }

        response.sendRedirect(ctx + "/support/desk");
    }
}