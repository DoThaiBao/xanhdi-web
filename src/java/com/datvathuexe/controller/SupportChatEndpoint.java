package com.datvathuexe.controller;

import com.datvathuexe.model.SupportTicket;
import com.datvathuexe.model.User;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.SupportStore;
import jakarta.servlet.http.HttpSession;
import jakarta.websocket.CloseReason;
import jakarta.websocket.HandshakeResponse;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.HandshakeRequest;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;
import jakarta.websocket.server.ServerEndpointConfig;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArraySet;

@ServerEndpoint(
    value = "/ws/support/{ticketCode}",
    configurator = SupportChatEndpoint.HttpSessionConfigurator.class
)
public class SupportChatEndpoint {

    private static final Map<String, Set<Session>> ROOMS = new ConcurrentHashMap<>();
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    public static class HttpSessionConfigurator extends ServerEndpointConfig.Configurator {
        @Override
        public void modifyHandshake(ServerEndpointConfig sec, HandshakeRequest request, HandshakeResponse response) {
            Object httpSession = request.getHttpSession();
            if (httpSession != null) {
                sec.getUserProperties().put("httpSession", httpSession);
            }
        }
    }

    @OnOpen
    public void onOpen(Session session, @PathParam("ticketCode") String ticketCode) {
        if (ticketCode == null || ticketCode.trim().isEmpty()) {
            closeQuietly(session, "Thiếu mã phiên hỗ trợ");
            return;
        }
        String code = ticketCode.trim();
        SupportTicket ticket = SupportStore.findByCode(code);
        if (ticket == null) {
            closeQuietly(session, "Phiên hỗ trợ không tồn tại");
            return;
        }

        HttpSession httpSession = (HttpSession) session.getUserProperties().get("httpSession");
        User currentUser = (httpSession != null) ? (User) httpSession.getAttribute("currentUser") : null;

        if (currentUser == null) {
            // Chặn truy cập ẩn danh vào ticket của người dùng đã đăng nhập
            if (ticket.getUserId() != null) {
                closeQuietly(session, "Yêu cầu đăng nhập");
                return;
            }
            session.getUserProperties().put("authRole", "CUSTOMER");
            session.getUserProperties().put("authName", "Khách vãng lai");
        } else {
            String role = currentUser.getRole() != null ? currentUser.getRole().toUpperCase() : "CUSTOMER";
            boolean isSupportStaff = "SUPPORT".equals(role) || "OPERATOR".equals(role) || "ADMIN".equals(role);

            if (!isSupportStaff && ticket.getUserId() != null && !ticket.getUserId().equals(currentUser.getId())) {
                closeQuietly(session, "Không có quyền truy cập phiên hỗ trợ này");
                return;
            }

            session.getUserProperties().put("authRole", isSupportStaff ? "SUPPORT" : "CUSTOMER");
            String displayName = (currentUser.getFullName() != null && !currentUser.getFullName().trim().isEmpty())
                    ? currentUser.getFullName().trim()
                    : (isSupportStaff ? "CSKH XanhDi" : "Khách hàng");
            session.getUserProperties().put("authName", displayName);
        }

        ROOMS.computeIfAbsent(code, k -> new CopyOnWriteArraySet<>()).add(session);
    }

    @OnMessage
    public void onMessage(String payload, Session session, @PathParam("ticketCode") String ticketCode) {
        if (ticketCode == null || payload == null || payload.trim().isEmpty()) return;
        String code = ticketCode.trim();

        SupportTicket ticket = SupportStore.findByCode(code);
        if (ticket == null || "CLOSED".equals(ticket.getStatus()) || "RESOLVED".equals(ticket.getStatus())) {
            pushEvent(code, "{\"event\":\"SESSION_CLOSED\",\"message\":\"Phiên hỗ trợ này đã kết thúc.\"}");
            return;
        }

        // Chỉ lấy phần nội dung tin nhắn, bỏ qua role và name do client gửi lên
        String message;
        if (payload.contains("|||")) {
            String[] parts = payload.split("\\|\\|\\|", 3);
            if (parts.length < 3) return;
            message = parts[2].trim();
        } else {
            message = payload.trim();
        }
        if (message.isEmpty()) return;

        String senderRole = (String) session.getUserProperties().getOrDefault("authRole", "CUSTOMER");
        String senderName = (String) session.getUserProperties().getOrDefault("authName", "Khách hàng");

        long newId = SupportStore.addMessage(code, senderRole, senderName, message);
        String createdAt = LocalDateTime.now().format(FMT);

        if ("SUPPORT".equals(senderRole) && ticket.getUserId() != null) {
            NotificationStore.push(
                    ticket.getUserId(),
                    "CSKH " + senderName + " đã phản hồi #" + code,
                    message,
                    "/home"
            );
        }

        String json = "{\"event\":\"MESSAGE\",\"id\":" + newId
                + ",\"senderRole\":\"" + esc(senderRole) + "\""
                + ",\"senderName\":\"" + esc(senderName) + "\""
                + ",\"message\":\"" + esc(message) + "\""
                + ",\"createdAt\":\"" + esc(createdAt) + "\"}";

        pushEvent(code, json);
    }

    @OnClose
    public void onClose(Session session, @PathParam("ticketCode") String ticketCode) {
        removeSession(ticketCode, session);
    }

    @OnError
    public void onError(Session session, Throwable throwable, @PathParam("ticketCode") String ticketCode) {
        removeSession(ticketCode, session);
    }

    public static void pushEvent(String ticketCode, String json) {
        if (ticketCode == null) return;
        Set<Session> set = ROOMS.get(ticketCode.trim());
        if (set == null) return;
        for (Session s : set) {
            if (s.isOpen()) {
                try {
                    s.getBasicRemote().sendText(json);
                } catch (IOException ignored) {
                }
            }
        }
    }

    private void removeSession(String ticketCode, Session session) {
        if (ticketCode == null) return;
        Set<Session> set = ROOMS.get(ticketCode.trim());
        if (set != null) {
            set.remove(session);
            if (set.isEmpty()) ROOMS.remove(ticketCode.trim());
        }
    }

    private void closeQuietly(Session session, String reason) {
        try {
            if (session != null && session.isOpen()) {
                session.close(new CloseReason(CloseReason.CloseCodes.VIOLATED_POLICY, reason));
            }
        } catch (IOException ignored) {
        }
    }

    public static String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "");
    }
}