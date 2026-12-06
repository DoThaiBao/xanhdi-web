package com.datvathuexe.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(name = "PolicyServlet", urlPatterns = {"/guide", "/policy"})
public class PolicyServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("effectiveDate", "01/01/2026");
        request.setAttribute("policyVersion", "v2.6");
        request.getRequestDispatcher("/WEB-INF/views/public/policy.jsp").forward(request, response);
    }
}