package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "WalletServlet", urlPatterns = {"/wallet"})
public class WalletServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.setAttribute("availableBalance", WalletStore.getAvailableBalance(user.getId()));
        request.setAttribute("pendingBalance", WalletStore.getPendingBalance(user.getId()));
        request.setAttribute("transactions", WalletStore.getTransactions(user.getId()));
        request.getRequestDispatcher("/WEB-INF/views/customer/wallet.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        

        String action = request.getParameter("action");
        long amount = 0L;
        try {
            amount = Long.parseLong(request.getParameter("amount"));
        } catch (Exception ignored) {}

        String ctx = request.getContextPath();
        if ("topup".equals(action) && amount >= 50_000L) {
            WalletStore.topUp(user.getId(), amount, "Nạp tiền nhanh qua VietQR (Demo)");
            String back = request.getParameter("returnTo");
            if ("checkout".equals(back)) {
                response.sendRedirect(ctx + "/rental/checkout?topup=1");
                return;
            }
            response.sendRedirect(ctx + "/wallet?msg=topup_ok");
            return;
        }

        if ("withdraw".equals(action) && amount >= 50_000L) {
            String bankInfo = request.getParameter("bankInfo");
            if (bankInfo == null || bankInfo.trim().isEmpty()) bankInfo = "Tài khoản ngân hàng liên kết";
            boolean ok = WalletStore.withdraw(user.getId(), amount, bankInfo.trim());
            response.sendRedirect(ctx + "/wallet?msg=" + (ok ? "withdraw_ok" : "insufficient"));
            return;
        }
        if ("demoRelease24h".equals(action)) {
            WalletStore.fastForward24hForDemo(user.getId());
            response.sendRedirect(ctx + "/wallet?msg=released_24h");
            return;
        }

        response.sendRedirect(ctx + "/wallet?msg=invalid");
    }
}