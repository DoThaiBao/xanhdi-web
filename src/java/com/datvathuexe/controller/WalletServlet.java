package com.datvathuexe.controller;

import com.datvathuexe.model.User;
import com.datvathuexe.util.DBConnection;
import com.datvathuexe.util.NotificationStore;
import com.datvathuexe.util.WalletStore;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ThreadLocalRandom;

@WebServlet(name = "WalletServlet", urlPatterns = {"/wallet"})
public class WalletServlet extends HttpServlet {

    private static volatile boolean tablesReady = false;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    private static final DateTimeFormatter CODE_DATE_FMT = DateTimeFormatter.ofPattern("yyMMdd");

    private static final int MAX_PIN_ATTEMPTS = 5;
    private static final long PIN_LOCK_MS = 60_000L;
    private static final ConcurrentHashMap<Integer, Object> USER_LOCKS = new ConcurrentHashMap<>();

    public static class SavedBankAccount {
        private int userId;
        private String bankName;
        private String accountHolder;
        private String accountNumber;
        private String pinHash;

        public int getUserId() { return userId; }
        public String getBankName() { return bankName; }
        public String getAccountHolder() { return accountHolder; }
        public String getAccountNumber() { return accountNumber; }
        public String getPinHash() { return pinHash; }

        public String getMaskedAccountNumber() {
            if (accountNumber == null || accountNumber.length() <= 4) return accountNumber;
            return "••••" + accountNumber.substring(accountNumber.length() - 4);
        }
    }

    public static class WithdrawalRequestItem {
        private long id;
        private String reqCode;
        private int userId;
        private long amount;
        private String bankName;
        private String accountHolder;
        private String accountNumber;
        private String status; // PENDING_APPROVAL | APPROVED | REJECTED
        private String createdAtText;
        private String processedAtText;

        public long getId() { return id; }
        public String getReqCode() { return reqCode; }
        public int getUserId() { return userId; }
        public long getAmount() { return amount; }
        public String getBankName() { return bankName; }
        public String getAccountHolder() { return accountHolder; }
        public String getAccountNumber() { return accountNumber; }
        public String getStatus() { return status; }
        public String getCreatedAtText() { return createdAtText; }
        public String getProcessedAtText() { return processedAtText; }

        public String getStatusLabel() {
            if ("APPROVED".equals(status)) return "Đã chuyển về thành công";
            if ("REJECTED".equals(status)) return "Đã từ chối";
            return "Đang phê duyệt rút tiền";
        }
    }

    private static Object lockForUser(int userId) {
        return USER_LOCKS.computeIfAbsent(userId, k -> new Object());
    }

    private static synchronized void ensureWithdrawTables() {
        if (tablesReady) return;
        String sqlBank = "CREATE TABLE IF NOT EXISTS user_withdraw_accounts ("
                + "user_id INT PRIMARY KEY,"
                + "bank_name VARCHAR(100) NOT NULL,"
                + "account_holder VARCHAR(120) NOT NULL,"
                + "account_number VARCHAR(40) NOT NULL,"
                + "withdraw_pin_hash VARCHAR(128) NOT NULL,"
                + "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";

        String sqlReq = "CREATE TABLE IF NOT EXISTS wallet_withdrawal_requests ("
                + "id BIGINT AUTO_INCREMENT PRIMARY KEY,"
                + "req_code VARCHAR(40) NOT NULL UNIQUE,"
                + "user_id INT NOT NULL,"
                + "amount BIGINT NOT NULL,"
                + "bank_name VARCHAR(100) NOT NULL,"
                + "account_holder VARCHAR(120) NOT NULL,"
                + "account_number VARCHAR(40) NOT NULL,"
                + "status VARCHAR(24) NOT NULL DEFAULT 'PENDING_APPROVAL',"
                + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,"
                + "processed_at DATETIME NULL,"
                + "INDEX idx_wwr_user_status (user_id, status)"
                + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";

        try (Connection conn = DBConnection.getConnection();
             Statement st = conn.createStatement()) {
            st.execute(sqlBank);
            st.execute(sqlReq);
            tablesReady = true;
        } catch (Exception e) {
            System.err.println("[WalletServlet.ensureWithdrawTables] " + e.getMessage());
        }
    }

    private static SavedBankAccount loadSavedBank(int userId) {
        ensureWithdrawTables();
        String sql = "SELECT * FROM user_withdraw_accounts WHERE user_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    SavedBankAccount acc = new SavedBankAccount();
                    acc.userId = rs.getInt("user_id");
                    acc.bankName = rs.getString("bank_name");
                    acc.accountHolder = rs.getString("account_holder");
                    acc.accountNumber = rs.getString("account_number");
                    acc.pinHash = rs.getString("withdraw_pin_hash");
                    return acc;
                }
            }
        } catch (Exception e) {
            System.err.println("[WalletServlet.loadSavedBank] " + e.getMessage());
        }
        return null;
    }

    private static boolean saveBankAccount(int userId, String bankName, String accountHolder,
                                           String accountNumber, String pinHash) {
        ensureWithdrawTables();
        String sql = "INSERT INTO user_withdraw_accounts (user_id, bank_name, account_holder, account_number, withdraw_pin_hash) "
                + "VALUES (?, ?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE bank_name = VALUES(bank_name), account_holder = VALUES(account_holder), "
                + "account_number = VALUES(account_number), withdraw_pin_hash = VALUES(withdraw_pin_hash)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, bankName);
            ps.setString(3, accountHolder);
            ps.setString(4, accountNumber);
            ps.setString(5, pinHash);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[WalletServlet.saveBankAccount] " + e.getMessage());
            return false;
        }
    }

    private static List<WithdrawalRequestItem> loadWithdrawRequests(int userId) {
        ensureWithdrawTables();
        List<WithdrawalRequestItem> list = new ArrayList<>();
        String sql = "SELECT * FROM wallet_withdrawal_requests WHERE user_id = ? ORDER BY id DESC LIMIT 20";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    WithdrawalRequestItem item = new WithdrawalRequestItem();
                    item.id = rs.getLong("id");
                    item.reqCode = rs.getString("req_code");
                    item.userId = rs.getInt("user_id");
                    item.amount = rs.getLong("amount");
                    item.bankName = rs.getString("bank_name");
                    item.accountHolder = rs.getString("account_holder");
                    item.accountNumber = rs.getString("account_number");
                    item.status = rs.getString("status");
                    Timestamp ct = rs.getTimestamp("created_at");
                    if (ct != null) item.createdAtText = ct.toLocalDateTime().format(FMT);
                    Timestamp pt = rs.getTimestamp("processed_at");
                    if (pt != null) item.processedAtText = pt.toLocalDateTime().format(FMT);
                    list.add(item);
                }
            }
        } catch (Exception e) {
            System.err.println("[WalletServlet.loadWithdrawRequests] " + e.getMessage());
        }
        return list;
    }

    /** Tạo yêu cầu rút tiền ở trạng thái Đang phê duyệt rút tiền (PENDING_APPROVAL) */
    private static boolean createPendingWithdraw(User user, long amount, String bankName,
                                                 String accountHolder, String accountNumber) {
        ensureWithdrawTables();
        String reqCode = "WD-" + LocalDate.now().format(CODE_DATE_FMT) + "-"
                + ThreadLocalRandom.current().nextInt(1000, 10000);

        boolean deducted = WalletStore.payFromWallet(
                user.getId(),
                amount,
                reqCode,
                "Đang phê duyệt rút tiền " + String.format("%,d", amount) + "đ về "
                        + bankName + " (" + accountNumber + ")"
        );
        if (!deducted) return false;

        String sql = "INSERT INTO wallet_withdrawal_requests "
                + "(req_code, user_id, amount, bank_name, account_holder, account_number, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, 'PENDING_APPROVAL')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, reqCode);
            ps.setInt(2, user.getId());
            ps.setLong(3, amount);
            ps.setString(4, bankName);
            ps.setString(5, accountHolder);
            ps.setString(6, accountNumber);
            ps.executeUpdate();

            NotificationStore.push(
                    user.getId(),
                    "Đang phê duyệt rút tiền #" + reqCode,
                    "Yêu cầu rút " + String.format("%,d", amount) + "đ về " + bankName
                            + " (" + accountNumber + ") đang ở chế độ Đang phê duyệt rút tiền.",
                    "/wallet"
            );
            return true;
        } catch (Exception e) {
            System.err.println("[WalletServlet.createPendingWithdraw] " + e.getMessage());
            WalletStore.refundToWallet(user.getId(), amount, reqCode, "Hoàn tiền do lỗi lưu yêu cầu rút tiền");
            return false;
        }
    }

    /** Chỉ ADMIN / OPERATOR mới được phép phê duyệt lệnh rút tiền */
    private static boolean approveWithdrawalRequest(String reqCode) {
        if (reqCode == null || reqCode.trim().isEmpty()) return false;
        ensureWithdrawTables();
        String selectSql = "SELECT * FROM wallet_withdrawal_requests WHERE req_code = ? AND status = 'PENDING_APPROVAL' LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(selectSql)) {
            ps.setString(1, reqCode.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return false;
                int targetUserId = rs.getInt("user_id");
                long amount = rs.getLong("amount");
                String bankName = rs.getString("bank_name");
                String accountNumber = rs.getString("account_number");

                try (PreparedStatement ups = conn.prepareStatement(
                        "UPDATE wallet_withdrawal_requests SET status = 'APPROVED', processed_at = NOW() "
                                + "WHERE req_code = ? AND status = 'PENDING_APPROVAL'")) {
                    ups.setString(1, reqCode.trim());
                    if (ups.executeUpdate() == 1) {
                        NotificationStore.push(
                                targetUserId,
                                "Đã chuyển về thành công #" + reqCode.trim(),
                                "Khoản rút " + String.format("%,d", amount) + "đ về " + bankName
                                        + " (" + accountNumber + ") đã được phê duyệt — Đã chuyển về thành công.",
                                "/wallet"
                        );
                        return true;
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("[WalletServlet.approveWithdrawalRequest] " + e.getMessage());
        }
        return false;
    }

    private static String hashPin(String pin6) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(pin6.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(digest.length * 2);
            for (byte b : digest) sb.append(String.format("%02x", b));
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("Lỗi mã hóa mật khẩu rút tiền", e);
        }
    }

    private static boolean pinMatches(String inputHash, String storedHash) {
        if (inputHash == null || storedHash == null) return false;
        return MessageDigest.isEqual(
                inputHash.getBytes(StandardCharsets.UTF_8),
                storedHash.getBytes(StandardCharsets.UTF_8)
        );
    }

    private static long parseAmountDigits(String raw) {
        if (raw == null) return 0L;
        String digitsOnly = raw.replaceAll("[^0-9]", "");
        if (digitsOnly.isEmpty()) return 0L;
        try {
            return Long.parseLong(digitsOnly);
        } catch (NumberFormatException e) {
            return 0L;
        }
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static Map<String, Object> buildBankMap(SavedBankAccount acc) {
        Map<String, Object> m = new HashMap<>();
        if (acc == null) return null;
        m.put("bankName", acc.getBankName());
        m.put("accountHolder", acc.getAccountHolder());
        m.put("accountNumber", acc.getAccountNumber());
        m.put("maskedAccountNumber", acc.getMaskedAccountNumber());
        return m;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        SavedBankAccount savedBank = loadSavedBank(user.getId());
        request.setAttribute("availableBalance", WalletStore.getAvailableBalance(user.getId()));
        request.setAttribute("pendingBalance", WalletStore.getPendingBalance(user.getId()));
        request.setAttribute("activeHolds", WalletStore.getActiveHolds(user.getId()));
        request.setAttribute("transactions", WalletStore.getTransactions(user.getId()));
        request.setAttribute("savedBank", savedBank);
        request.setAttribute("savedBankMap", buildBankMap(savedBank));
        request.setAttribute("hasSavedBank", savedBank != null);
        request.setAttribute("withdrawRequests", loadWithdrawRequests(user.getId()));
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
        String action = trim(request.getParameter("action"));

        if ("demoRelease24h".equals(action)) {
            WalletStore.fastForward24hForDemo(user.getId());
            response.sendRedirect(ctx + "/wallet?msg=released_24h");
            return;
        }

        // Chỉ quản trị viên hoặc điều phối viên nội bộ mới được duyệt lệnh rút tiền
        if ("approveWithdraw".equals(action)) {
            String role = user.getRole();
            if (!"ADMIN".equals(role) && !"OPERATOR".equals(role)) {
                response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=forbidden");
                return;
            }
            String reqCode = trim(request.getParameter("reqCode"));
            boolean ok = approveWithdrawalRequest(reqCode);
            response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=" + (ok ? "withdraw_transferred" : "invalid"));
            return;
        }

        long amount = parseAmountDigits(request.getParameter("amount"));

        if ("topup".equals(action)) {
            if (amount < 50_000L || amount > 50_000_000L) {
                response.sendRedirect(ctx + "/wallet?tab=topup&msg=invalid_amount");
                return;
            }
            WalletStore.topUp(user.getId(), amount, "Nạp tiền qua QR ZaloPay");
            String back = trim(request.getParameter("returnTo"));
            if ("checkout".equals(back)) {
                response.sendRedirect(ctx + "/rental/checkout?topup=1");
                return;
            }
            response.sendRedirect(ctx + "/wallet?tab=topup&msg=topup_ok");
            return;
        }

        if ("withdraw".equals(action)) {
            if (amount < 50_000L || amount > 100_000_000L) {
                response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=invalid_amount");
                return;
            }

            long now = System.currentTimeMillis();
            Long pinLockedUntil = (Long) session.getAttribute("WITHDRAW_PIN_LOCKED_UNTIL");
            if (pinLockedUntil != null && now < pinLockedUntil) {
                response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=pin_locked");
                return;
            }

            String pin6 = trim(request.getParameter("withdrawPin"));
            if (!pin6.matches("^[0-9]{6}$")) {
                response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=pin_format");
                return;
            }
            String inputPinHash = hashPin(pin6);

            synchronized (lockForUser(user.getId())) {
                if (WalletStore.getAvailableBalance(user.getId()) < amount) {
                    response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=insufficient");
                    return;
                }

                SavedBankAccount existingBank = loadSavedBank(user.getId());
                boolean forceEditBank = "1".equals(request.getParameter("editBank"));

                String bankName;
                String accountHolder;
                String accountNumber;

                if (existingBank != null && !forceEditBank) {
                    if (!pinMatches(inputPinHash, existingBank.getPinHash())) {
                        recordPinFailure(session, now);
                        response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=pin_wrong");
                        return;
                    }
                    clearPinFailure(session);
                    bankName = existingBank.getBankName();
                    accountHolder = existingBank.getAccountHolder();
                    accountNumber = existingBank.getAccountNumber();
                } else {
                    // Nếu đã có PIN cũ mà đổi ngân hàng, yêu cầu xác nhận PIN hiện tại (nếu form gửi kèm currentWithdrawPin)
                    if (existingBank != null) {
                        String currentPin = trim(request.getParameter("currentWithdrawPin"));
                        if (!currentPin.isEmpty() && !pinMatches(hashPin(currentPin), existingBank.getPinHash())) {
                            recordPinFailure(session, now);
                            response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=pin_wrong");
                            return;
                        }
                    }

                    bankName = trim(request.getParameter("bankName"));
                    accountHolder = trim(request.getParameter("accountHolder")).toUpperCase();
                    accountNumber = trim(request.getParameter("accountNumber")).replaceAll("[^0-9]", "");

                    if (bankName.isEmpty() || accountHolder.isEmpty() || accountNumber.length() < 6 || accountNumber.length() > 24) {
                        response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=bank_missing");
                        return;
                    }
                    if (!saveBankAccount(user.getId(), bankName, accountHolder, accountNumber, inputPinHash)) {
                        response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=bank_missing");
                        return;
                    }
                    clearPinFailure(session);
                }

                boolean created = createPendingWithdraw(user, amount, bankName, accountHolder, accountNumber);
                response.sendRedirect(ctx + "/wallet?tab=withdraw&msg=" + (created ? "withdraw_pending" : "insufficient"));
                return;
            }
        }

        response.sendRedirect(ctx + "/wallet?msg=invalid");
    }

    private void recordPinFailure(HttpSession session, long now) {
        Integer failsObj = (Integer) session.getAttribute("WITHDRAW_PIN_FAILS");
        int fails = (failsObj == null ? 0 : failsObj) + 1;
        if (fails >= MAX_PIN_ATTEMPTS) {
            session.setAttribute("WITHDRAW_PIN_LOCKED_UNTIL", now + PIN_LOCK_MS);
            session.setAttribute("WITHDRAW_PIN_FAILS", 0);
        } else {
            session.setAttribute("WITHDRAW_PIN_FAILS", fails);
        }
    }

    private void clearPinFailure(HttpSession session) {
        session.removeAttribute("WITHDRAW_PIN_FAILS");
        session.removeAttribute("WITHDRAW_PIN_LOCKED_UNTIL");
    }
}