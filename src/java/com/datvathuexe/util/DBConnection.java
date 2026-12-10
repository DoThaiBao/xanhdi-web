package com.datvathuexe.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.sql.Connection;
import java.sql.SQLException;

public class DBConnection {
    private static final String DEFAULT_URL =
            "jdbc:mysql://mysql-3e22e4be-xanhdi.e.aivencloud.com:23438/defaultdb"
            + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh"
            + "&sslMode=REQUIRED&connectTimeout=6000&socketTimeout=8000"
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

        String url = ensureParams(resolveConfig("DB_URL", DEFAULT_URL));
        String user = resolveConfig("DB_USER", DEFAULT_USER);
        String password = resolveConfig("DB_PASSWORD", PASSWORD_DEFAULT);

        HikariConfig config = new HikariConfig();
        config.setJdbcUrl(url);
        config.setUsername(user);
        config.setPassword(password);
        config.setPoolName("XanhDiHikariPool");

        // Phù hợp môi trường cloud + Aiven Free/giới hạn kết nối đồng thời
        config.setMaximumPoolSize(6);
        config.setMinimumIdle(2);
        config.setConnectionTimeout(6000);
        config.setIdleTimeout(240000);      // Nhỏ hơn thời gian idle timeout phía server/firewall
        config.setMaxLifetime(900000);      // 15 phút làm mới kết nối tránh socket chết ngầm
        config.setKeepaliveTime(120000);    // 2 phút ping giữ kết nối ấm qua mạng/SSL

        config.addDataSourceProperty("useUnicode", "true");
        config.addDataSourceProperty("characterEncoding", "UTF-8");
        config.addDataSourceProperty("useServerPrepStmts", "true");

        return new HikariDataSource(config);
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
        if (!result.contains("sslMode=")) {
            result += (result.contains("?") ? "&" : "?") + "sslMode=REQUIRED";
        }
        if (!result.contains("connectTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "connectTimeout=6000";
        }
        if (!result.contains("socketTimeout=")) {
            result += (result.contains("?") ? "&" : "?") + "socketTimeout=8000";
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
}