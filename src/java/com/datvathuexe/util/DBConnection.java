package com.datvathuexe.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.sql.Connection;
import java.sql.SQLException;

public class DBConnection {
    private static final String LOCAL_XAMPP_URL =
            "jdbc:mysql://localhost:3306/xanhdi_db"
            + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh"
            + "&sslMode=PREFERRED&connectTimeout=8000&socketTimeout=15000"
            + "&cachePrepStmts=true&prepStmtCacheSize=250&prepStmtCacheSqlLimit=2048"
            + "&useServerPrepStmts=true&tcpKeepAlive=true";
    private static final String LOCAL_XAMPP_USER = "root";
    private static final String LOCAL_XAMPP_PASSWORD = "";

    private static final String DEFAULT_URL =
            "jdbc:mysql://mysql-3e22e4be-xanhdi.e.aivencloud.com:23438/defaultdb"
            + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh"
            + "&sslMode=REQUIRED&connectTimeout=8000&socketTimeout=15000"
            + "&cachePrepStmts=true&prepStmtCacheSize=250&prepStmtCacheSqlLimit=2048"
            + "&useServerPrepStmts=true&tcpKeepAlive=true";
    private static final String DEFAULT_USER = "avnadmin";
    private static final String PASSWORD_DEFAULT = "";

    public static final String DB_OFFLINE_MSG =
            "Không thể kết nối đến máy chủ cơ sở dữ liệu (Server). Vui lòng thử lại sau ít phút.";

    private static volatile HikariDataSource dataSource;
    private static final Object POOL_LOCK = new Object();

    // Cache trạng thái ping DB 10 giây để tránh bắn thêm 1 vòng SSL round-trip tới Aiven ở mọi request
    private static volatile long lastReachableCheckMs = 0L;
    private static volatile boolean lastReachableResult = false;
    private static final long REACHABLE_CACHE_TTL_MS = 10_000L;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    private static HikariDataSource getOrCreateDataSource() {
        HikariDataSource current = dataSource;
        if (current != null && !current.isClosed()) {
            return current;
        }

        synchronized (POOL_LOCK) {
            if (dataSource != null && !dataSource.isClosed()) {
                return dataSource;
            }

            String envUrl = resolveConfig("DB_URL", null);
            String envUser = resolveConfig("DB_USER", null);
            String envPass = resolveConfig("DB_PASSWORD", null);

            String rawUrl;
            String user;
            String password;
            boolean isLocalMode = false;

            if (envUrl != null && !envUrl.isEmpty()) {
                rawUrl = envUrl;
                user = (envUser != null && !envUser.isEmpty()) ? envUser : DEFAULT_USER;
                password = (envPass != null) ? envPass : PASSWORD_DEFAULT;
                isLocalMode = rawUrl.contains("localhost") || rawUrl.contains("127.0.0.1");
            } else if (isLocalPortOpen("127.0.0.1", 3306, 200)) {
                rawUrl = LOCAL_XAMPP_URL;
                user = (envUser != null && !envUser.isEmpty()) ? envUser : LOCAL_XAMPP_USER;
                password = (envPass != null) ? envPass : LOCAL_XAMPP_PASSWORD;
                isLocalMode = true;
            } else {
                rawUrl = DEFAULT_URL;
                user = (envUser != null && !envUser.isEmpty()) ? envUser : DEFAULT_USER;
                password = (envPass != null) ? envPass : PASSWORD_DEFAULT;
            }

            String url = ensureParams(rawUrl);

            HikariConfig config = new HikariConfig();
            config.setJdbcUrl(url);
            config.setUsername(user);
            config.setPassword(password);
            config.setPoolName("XanhDiHikariPool");

            // Giữ sẵn 2 kết nối ấm trên Cloud để không phải bắt tay SSL lại từ đầu mỗi lần tải trang
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(isLocalMode ? 1 : 2);
            config.setInitializationFailTimeout(-1);
            config.setConnectionTimeout(8000);
            config.setValidationTimeout(3000);
            config.setIdleTimeout(180000);
            config.setMaxLifetime(540000);
            config.setKeepaliveTime(45000);

            config.addDataSourceProperty("useUnicode", "true");
            config.addDataSourceProperty("characterEncoding", "UTF-8");
            config.addDataSourceProperty("useServerPrepStmts", "true");
            config.addDataSourceProperty("tcpKeepAlive", "true");

            dataSource = new HikariDataSource(config);
            return dataSource;
        }
    }

    private static boolean isLocalPortOpen(String host, int port, int timeoutMs) {
        try (Socket socket = new Socket()) {
            socket.connect(new InetSocketAddress(host, port), timeoutMs);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private static String resolveConfig(String key, String def) {
        String prop = System.getProperty(key);
        if (prop != null && !prop.trim().isEmpty()) {
            return prop.trim();
        }
        String env = System.getenv(key);
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        return def;
    }

    private static String ensureParams(String rawUrl) {
        String result = rawUrl;
        boolean isLocal = result.contains("localhost") || result.contains("127.0.0.1");
        if (!result.contains("sslMode=")) {
            String defaultSsl = isLocal ? "PREFERRED" : "REQUIRED";
            result += (result.contains("?") ? "&" : "?") + "sslMode=" + defaultSsl;
        }
        if (!result.contains("serverTimezone=")) {
            result += (result.contains("?") ? "&" : "?") + "serverTimezone=Asia/Ho_Chi_Minh";
        }
        if (!result.contains("connectTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "connectTimeout=8000";
        }
        if (!result.contains("socketTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "socketTimeout=15000";
        }
        if (!result.contains("tcpKeepAlive=")) {
            result += (result.contains("?") ? "&" : "?") + "tcpKeepAlive=true";
        }
        return result;
    }

    public static Connection getConnection() throws SQLException {
        try {
            Connection conn = getOrCreateDataSource().getConnection();
            lastReachableResult = true;
            lastReachableCheckMs = System.currentTimeMillis();
            return conn;
        } catch (Exception ex) {
            lastReachableResult = false;
            lastReachableCheckMs = System.currentTimeMillis();
            // KHÔNG đóng hủy toàn bộ dataSource khi chỉ 1 request timeout; HikariCP sẽ tự phục hồi kết nối
            if (ex instanceof SQLException) {
                throw (SQLException) ex;
            }
            throw new SQLException(DB_OFFLINE_MSG, ex);
        }
    }

    public static boolean isDatabaseReachable() {
        long now = System.currentTimeMillis();
        if (now - lastReachableCheckMs < REACHABLE_CACHE_TTL_MS) {
            return lastReachableResult;
        }
        try (Connection conn = getConnection()) {
            boolean ok = (conn != null && conn.isValid(3));
            lastReachableResult = ok;
            lastReachableCheckMs = System.currentTimeMillis();
            return ok;
        } catch (Exception e) {
            lastReachableResult = false;
            lastReachableCheckMs = System.currentTimeMillis();
            return false;
        }
    }

    public static void closePool() {
        synchronized (POOL_LOCK) {
            try {
                if (dataSource != null && !dataSource.isClosed()) {
                    dataSource.close();
                }
            } catch (Exception ignored) {
            } finally {
                dataSource = null;
            }
        }
        try {
            com.mysql.cj.jdbc.AbandonedConnectionCleanupThread.checkedShutdown();
        } catch (Exception ignored) {
        }
    }
}