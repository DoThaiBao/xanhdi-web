package com.datvathuexe.controller;

import com.datvathuexe.model.SupportTicket;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.SupportStore;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArraySet;

@ServerEndpoint("/ws/support/{ticketCode}")
public class SupportChatEndpoint {

    private static final Map<String, Set<Session>> ROOMS = new ConcurrentHashMap<>();
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    @OnOpen
    public void onOpen(Session session, @PathParam("ticketCode") String ticketCode) {
        if (ticketCode == null || ticketCode.trim().isEmpty()) return;
        ROOMS.computeIfAbsent(ticketCode.trim(), k -> new CopyOnWriteArraySet<>()).add(session);
    }

    @OnMessage
    public void onMessage(String payload, Session session, @PathParam("ticketCode") String ticketCode) {
        if (ticketCode == null || payload == null || payload.trim().isEmpty()) return;
        String code = ticketCode.trim();

        // Kiểm tra chặt: nếu phiên đã đóng thì từ chối nhận thêm tin nhắn
        SupportTicket ticket = SupportStore.findByCode(code);
        if (ticket == null || "CLOSED".equals(ticket.getStatus()) || "RESOLVED".equals(ticket.getStatus())) {
            pushEvent(code, "{\"event\":\"SESSION_CLOSED\",\"message\":\"Phiên hỗ trợ này đã kết thúc.\"}");
            return;
        }

        String[] parts = payload.split("\\|\\|\\|", 3);
        if (parts.length < 3) return;

        String senderRole = parts[0].trim();
        String senderName = parts[1].trim();
        String message = parts[2].trim();
        if (message.isEmpty()) return;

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

    public static String esc(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "");
    }
}