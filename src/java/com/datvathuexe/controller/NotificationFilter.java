package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.RentalStore;
import com.datvathuexe.util.RideStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Collections;
import java.util.concurrent.atomic.AtomicLong;

@WebFilter("/*")
public class NotificationFilter implements Filter {

    private static final AtomicLong LAST_REFUND_SWEEP = new AtomicLong(0L);
    private static final long SWEEP_INTERVAL_MS = 30_000L;

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        if (req instanceof HttpServletRequest) {
            HttpServletRequest httpReq = (HttpServletRequest) req;
            String ctx = httpReq.getContextPath();
            String uri = httpReq.getRequestURI();
            String path = (ctx != null && !ctx.isEmpty() && uri.startsWith(ctx))
                    ? uri.substring(ctx.length())
                    : uri;

            if (isExcludedPath(path)) {
                chain.doFilter(req, res);
                return;
            }

            HttpSession session = httpReq.getSession(false);
            if (session != null) {
                User user = (User) session.getAttribute("currentUser");
                if (user != null) {
                    long now = System.currentTimeMillis();
                    long last = LAST_REFUND_SWEEP.get();
                    if (now - last >= SWEEP_INTERVAL_MS && LAST_REFUND_SWEEP.compareAndSet(last, now)) {
                        try {
                            RentalStore.processPendingRefunds();
                        } catch (Throwable ignored) {}
                        try {
                            RideStore.processPendingRefunds();
                        } catch (Throwable ignored) {}
                    }

                    try {
                        httpReq.setAttribute("notifications", NotificationStore.findByUserId(user.getId()));
                        httpReq.setAttribute("unreadCount", NotificationStore.countUnread(user.getId()));
                    } catch (Throwable ignored) {
                        httpReq.setAttribute("notifications", Collections.emptyList());
                        httpReq.setAttribute("unreadCount", 0);
                    }
                    try {
                        httpReq.setAttribute("walletBalance", WalletStore.getAvailableBalance(user.getId()));
                        httpReq.setAttribute("walletPending", WalletStore.getPendingBalance(user.getId()));
                    } catch (Throwable ignored) {
                        httpReq.setAttribute("walletBalance", 0L);
                        httpReq.setAttribute("walletPending", 0L);
                    }
                }
            }
        }
        chain.doFilter(req, res);
    }

    private boolean isExcludedPath(String path) {
        if (path == null) return false;
        String lower = path.toLowerCase();
        return lower.startsWith("/assets/")
                || lower.startsWith("/static/")
                || lower.startsWith("/css/")
                || lower.startsWith("/js/")
                || lower.startsWith("/images/")
                || lower.startsWith("/img/")
                || lower.startsWith("/media/")
                || lower.startsWith("/api/")
                || lower.startsWith("/ws/")
                || lower.endsWith(".css")
                || lower.endsWith(".js")
                || lower.endsWith(".png")
                || lower.endsWith(".jpg")
                || lower.endsWith(".jpeg")
                || lower.endsWith(".webp")
                || lower.endsWith(".gif")
                || lower.endsWith(".svg")
                || lower.endsWith(".ico")
                || lower.endsWith(".woff")
                || lower.endsWith(".woff2")
                || lower.endsWith(".map");
    }
}