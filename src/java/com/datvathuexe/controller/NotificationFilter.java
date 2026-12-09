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

@WebFilter("/*")
public class NotificationFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        if (req instanceof HttpServletRequest) {
            HttpServletRequest httpReq = (HttpServletRequest) req;
            HttpSession session = httpReq.getSession(false);
            if (session != null) {
                User user = (User) session.getAttribute("currentUser");
                if (user != null) {
                    try {
                        RentalStore.processPendingRefunds();
                    } catch (Throwable ignored) {}
                    try {
                        RideStore.processPendingRefunds();
                    } catch (Throwable ignored) {}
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
}