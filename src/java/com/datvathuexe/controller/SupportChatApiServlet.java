package com.datvathuexe.controller;

import com.datvathuexe.model.SupportTicket;
import com.datvathuexe.model.User;
import com.datvathuexe.util.SupportStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;

@WebServlet(name = "SupportChatApiServlet", urlPatterns = {"/api/support/chat"})
public class SupportChatApiServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String ticketCode = trim(request.getParameter("ticketCode"));
        long afterId = parseLong(request.getParameter("afterId"), 0L);

        PrintWriter out = response.getWriter();
        if (ticketCode.isEmpty()) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.print("{\"ok\":false,\"messages\":[]}");
            return;
        }

        SupportTicket ticket = SupportStore.findByCode(ticketCode);
        if (ticket == null) {
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            out.print("{\"ok\":false,\"error\":\"Không tìm thấy phiên hỗ trợ.\",\"messages\":[]}");
            return;
        }

        // Kiểm tra quyền: nếu ticket thuộc về user đã đăng nhập thì session phải khớp
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (ticket.getUserId() != null) {
            if (currentUser == null || !ticket.getUserId().equals(currentUser.getId())) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                out.print("{\"ok\":false,\"error\":\"Bạn không có quyền truy cập phiên hỗ trợ này.\",\"messages\":[]}");
                return;
            }
        }

        int queuePos = "WAITING".equals(ticket.getStatus()) ? SupportStore.getQueuePosition(ticketCode) : 0;

        // SỬA LỖI CHÍNH: List<Map<String, Object>>
        List<Map<String, Object>> msgs = SupportStore.getMessages(ticketCode, afterId);

        StringBuilder sb = new StringBuilder();
        sb.append("{\"ok\":true");
        sb.append(",\"status\":\"").append(esc(ticket.getStatus())).append("\"");
        sb.append(",\"queuePos\":").append(queuePos);
        sb.append(",\"staffCode\":\"").append(esc(ticket.getAssignedStaffCode())).append("\"");
        sb.append(",\"staffName\":\"").append(esc(ticket.getAssignedStaffName())).append("\"");
        sb.append(",\"messages\":[");
        for (int i = 0; i < msgs.size(); i++) {
            Map<String, Object> m = msgs.get(i);
            if (i > 0) sb.append(",");
            sb.append("{\"id\":").append(m.get("id"))
              .append(",\"senderRole\":\"").append(esc((String) m.get("senderRole"))).append("\"")
              .append(",\"senderName\":\"").append(esc((String) m.get("senderName"))).append("\"")
              .append(",\"message\":\"").append(esc((String) m.get("message"))).append("\"")
              .append(",\"createdAt\":\"").append(esc((String) m.get("createdAt"))).append("\"}");
        }
        sb.append("]}");
        out.print(sb.toString());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String action = trim(request.getParameter("action"));

        if ("connect".equals(action)) {
            String note = trim(request.getParameter("message"));
            SupportTicket ticket = SupportStore.createChatSession(currentUser, null, null, note);
            if (ticket == null) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print("{\"ok\":false,\"error\":\"Không thể kết nối máy chủ hỗ trợ.\"}");
                return;
            }
            int queuePos = "WAITING".equals(ticket.getStatus()) ? SupportStore.getQueuePosition(ticket.getTicketCode()) : 0;
            out.print("{\"ok\":true"
                    + ",\"ticketCode\":\"" + esc(ticket.getTicketCode()) + "\""
                    + ",\"status\":\"" + esc(ticket.getStatus()) + "\""
                    + ",\"queuePos\":" + queuePos
                    + ",\"staffCode\":\"" + esc(ticket.getAssignedStaffCode()) + "\""
                    + ",\"staffName\":\"" + esc(ticket.getAssignedStaffName()) + "\"}");
            return;
        }

        if ("send".equals(action)) {
            String ticketCode = trim(request.getParameter("ticketCode"));
            String message = trim(request.getParameter("message"));
            if (ticketCode.isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"ok\":false,\"error\":\"Thiếu ticketCode.\"}");
                return;
            }
            if (message.isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.print("{\"ok\":false,\"error\":\"Tin nhắn không được để trống.\"}");
                return;
            }

            SupportTicket ticket = SupportStore.findByCode(ticketCode);
            if (ticket == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                out.print("{\"ok\":false,\"error\":\"Không tìm thấy phiên hỗ trợ.\",\"closed\":true}");
                return;
            }
            if ("CLOSED".equals(ticket.getStatus()) || "RESOLVED".equals(ticket.getStatus())) {
                response.setStatus(HttpServletResponse.SC_CONFLICT);
                out.print("{\"ok\":false,\"error\":\"Phiên hỗ trợ đã kết thúc.\",\"closed\":true}");
                return;
            }

            // Kiểm tra quyền sở hữu ticket
            if (ticket.getUserId() != null) {
                if (currentUser == null || !ticket.getUserId().equals(currentUser.getId())) {
                    response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    out.print("{\"ok\":false,\"error\":\"Bạn không có quyền gửi tin nhắn vào phiên này.\"}");
                    return;
                }
            }

            String senderName = currentUser != null ? currentUser.getFullName() : "Khách hàng";
            long msgId = SupportStore.addMessage(ticketCode, "CUSTOMER", senderName, message);
            if (msgId < 0) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.print("{\"ok\":false,\"error\":\"Không thể gửi tin nhắn.\"}");
                return;
            }
            out.print("{\"ok\":true,\"id\":" + msgId + "}");
            return;
        }

        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        out.print("{\"ok\":false,\"error\":\"Action không hợp lệ.\"}");
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private long parseLong(String s, long def) {
        if (s == null || s.trim().isEmpty()) return def;
        try {
            return Long.parseLong(s.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    /** Tự implement esc — không phụ thuộc SupportChatEndpoint. */
    private String esc(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"':  sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }
}