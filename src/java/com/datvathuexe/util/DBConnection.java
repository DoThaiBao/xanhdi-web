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
            + "&sslMode=PREFERRED&connectTimeout=8000&socketTimeout=12000"
            + "&cachePrepStmts=true&prepStmtCacheSize=250&prepStmtCacheSqlLimit=2048";
    private static final String LOCAL_XAMPP_USER = "root";
    private static final String LOCAL_XAMPP_PASSWORD = "";

    private static final String DEFAULT_URL =
            "jdbc:mysql://mysql-3e22e4be-xanhdi.e.aivencloud.com:23438/defaultdb"
            + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh"
            + "&sslMode=REQUIRED&connectTimeout=10000&socketTimeout=15000"
            + "&cachePrepStmts=true&prepStmtCacheSize=250&prepStmtCacheSqlLimit=2048";
    private static final String DEFAULT_USER = "avnadmin";
    private static final String PASSWORD_DEFAULT = "";

    public static final String DB_OFFLINE_MSG =
            "Không thể kết nối đến máy chủ cơ sở dữ liệu (Server). Vui lòng thử lại sau ít phút.";

    private static final HikariDataSource DATA_SOURCE = createDataSource();

    private static HikariDataSource createDataSource() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Không tìm thấy MySQL JDBC Driver (mysql-connector-j)", e);
        }

        String envUrl = resolveConfig("DB_URL", null);
        String envUser = resolveConfig("DB_USER", null);
        String envPass = resolveConfig("DB_PASSWORD", null);

        String rawUrl;
        String user;
        String password;

        if (envUrl != null && !envUrl.isEmpty()) {
            rawUrl = envUrl;
            user = (envUser != null && !envUser.isEmpty()) ? envUser : DEFAULT_USER;
            password = (envPass != null) ? envPass : PASSWORD_DEFAULT;
        } else if (isLocalPortOpen("127.0.0.1", 3306, 400)) {
            rawUrl = LOCAL_XAMPP_URL;
            user = (envUser != null && !envUser.isEmpty()) ? envUser : LOCAL_XAMPP_USER;
            password = (envPass != null) ? envPass : LOCAL_XAMPP_PASSWORD;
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

        config.setMaximumPoolSize(6);
        config.setMinimumIdle(1);
        config.setConnectionTimeout(12000);
        config.setIdleTimeout(180000);
        config.setMaxLifetime(600000);
        config.setKeepaliveTime(90000);

        config.addDataSourceProperty("useUnicode", "true");
        config.addDataSourceProperty("characterEncoding", "UTF-8");
        config.addDataSourceProperty("useServerPrepStmts", "true");

        return new HikariDataSource(config);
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
        if (!result.contains("connectTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "connectTimeout=10000";
        }
        if (!result.contains("socketTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "socketTimeout=15000";
        }
        return result;
    }

    public static Connection getConnection() throws SQLException {
        return DATA_SOURCE.getConnection();
    }

    public static boolean isDatabaseReachable() {
        try (Connection conn = getConnection()) {
            return conn != null && conn.isValid(4);
        } catch (Exception e) {
            return false;
        }
    }

    public static void closePool() {
        try {
            if (DATA_SOURCE != null && !DATA_SOURCE.isClosed()) {
                DATA_SOURCE.close();
            }
        } catch (Exception ignored) {
        }
        try {
            com.mysql.cj.jdbc.AbandonedConnectionCleanupThread.checkedShutdown();
        } catch (Exception ignored) {
        }
    }
}