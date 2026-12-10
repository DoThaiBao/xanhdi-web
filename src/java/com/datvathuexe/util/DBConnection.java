package com.datvathuexe.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    private static final String DEFAULT_URL =
            "jdbc:mysql://mysql-3e22e4be-xanhdi.e.aivencloud.com:23438/defaultdb"
            + "?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Ho_Chi_Minh"
            + "&sslMode=REQUIRED&connectTimeout=6000&socketTimeout=8000";
    private static final String DEFAULT_USER = "avnadmin";
    private static final String PASSWORD_DEFAULT = "";

    private static final String URL = ensureParams(resolveConfig("DB_URL", DEFAULT_URL));
    private static final String USER = resolveConfig("DB_USER", DEFAULT_USER);
    private static final String PASSWORD = resolveConfig("DB_PASSWORD", PASSWORD_DEFAULT);

    public static final String DB_OFFLINE_MSG =
            "Không thể kết nối đến máy chủ cơ sở dữ liệu (Server). Vui lòng thử lại sau ít phút.";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            DriverManager.setLoginTimeout(6);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Không tìm thấy MySQL JDBC Driver (mysql-connector-j)", e);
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
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /** Kiểm tra nhanh xem CSDL có đang kết nối được hay không */
    public static boolean isDatabaseReachable() {
        try (Connection conn = getConnection()) {
            return conn != null && conn.isValid(4);
        } catch (Exception e) {
            return false;
        }
    }
}