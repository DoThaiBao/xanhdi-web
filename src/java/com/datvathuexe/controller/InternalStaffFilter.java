package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter(urlPatterns = {
    "/cars", "/car/detail",
    "/rental/book", "/rental/checkout", "/rental/confirm", "/invoice",
    "/ride/book", "/ride/detail",
    "/customer/*", "/wallet", "/guide"
})
public class InternalStaffFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user != null) {
            String role = user.getRole();
            String ctx = request.getContextPath();
            if ("SUPPORT".equals(role)) {
                response.sendRedirect(ctx + "/support/desk");
                return;
            }
            if ("OPERATOR".equals(role)) {
                response.sendRedirect(ctx + "/operator/dashboard");
                return;
            }
            if ("ADMIN".equals(role)) {
                response.sendRedirect(ctx + "/admin/dashboard");
                return;
            }
        }

        chain.doFilter(req, res);
    }
}