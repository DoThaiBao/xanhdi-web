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
        request.setAttribute("activeHolds", WalletStore.getActiveHolds(user.getId()));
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

        String ctx = request.getContextPath();
        String action = request.getParameter("action");

        if ("demoRelease24h".equals(action)) {
            WalletStore.fastForward24hForDemo(user.getId());
            response.sendRedirect(ctx + "/wallet?msg=released_24h");
            return;
        }

        long amount = 0L;
        try {
            amount = Long.parseLong(request.getParameter("amount"));
        } catch (Exception ignored) {
        }

        if ("topup".equals(action) && amount >= 50_000L) {
            WalletStore.topUp(user.getId(), amount, "Nạp tiền qua mã QR Demo (VietQR)");
            String back = request.getParameter("returnTo");
            if ("checkout".equals(back)) {
                response.sendRedirect(ctx + "/rental/checkout?topup=1");
                return;
            }
            response.sendRedirect(ctx + "/wallet?msg=topup_ok");
            return;
        }

        if ("withdraw".equals(action) && amount >= 50_000L) {
            String bankName = request.getParameter("bankName");
            String accountNumber = request.getParameter("accountNumber");
            String accountHolder = request.getParameter("accountHolder");

            StringBuilder bankInfo = new StringBuilder();
            if (bankName != null && !bankName.trim().isEmpty()) {
                bankInfo.append(bankName.trim());
            }
            if (accountNumber != null && !accountNumber.trim().isEmpty()) {
                if (bankInfo.length() > 0) bankInfo.append(" - ");
                bankInfo.append(accountNumber.trim());
            }
            if (accountHolder != null && !accountHolder.trim().isEmpty()) {
                if (bankInfo.length() > 0) bankInfo.append(" (");
                bankInfo.append(accountHolder.trim().toUpperCase());
                if (bankName != null || accountNumber != null) bankInfo.append(")");
            }
            if (bankInfo.length() == 0) {
                bankInfo.append("Tài khoản ngân hàng liên kết (QR Demo)");
            }

            boolean ok = WalletStore.withdraw(user.getId(), amount, bankInfo.toString() + " [QR Demo]");
            response.sendRedirect(ctx + "/wallet?msg=" + (ok ? "withdraw_ok" : "insufficient"));
            return;
        }

        response.sendRedirect(ctx + "/wallet?msg=invalid");
    }
}