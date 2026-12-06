package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.NotificationStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "NotificationServlet", urlPatterns = {"/notifications"})
public class NotificationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user != null) {
            NotificationStore.markAllRead(user.getId());
        }
        String referer = request.getHeader("Referer");
        response.sendRedirect(referer != null ? referer : (request.getContextPath() + "/home"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user != null) {
            NotificationStore.markAllRead(user.getId());
            if ("OWNER".equals(user.getRole())) {
                response.sendRedirect(request.getContextPath() + "/owner/dashboard");
                return;
            }
            response.sendRedirect(request.getContextPath() + "/customer/rentals");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/login");
    }
}