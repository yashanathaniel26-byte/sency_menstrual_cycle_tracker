package com.sency.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * JDBC configuration for connecting to local XAMPP MySQL/MariaDB.
 */
public final class DatabaseConfig {
    private static final String DEFAULT_URL =
            "jdbc:mysql://127.0.0.1:3306/sency_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASSWORD = "";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("MySQL JDBC Driver not found: " + e.getMessage());
        }
    }

    private DatabaseConfig() {
    }

    public static Connection getConnection() throws SQLException {
        String url = getSetting("SENCY_DB_URL", DEFAULT_URL);
        String user = getSetting("SENCY_DB_USER", DEFAULT_USER);
        String password = getSetting("SENCY_DB_PASSWORD", DEFAULT_PASSWORD);
        return DriverManager.getConnection(url, user, password);
    }

    public static boolean testConnection() {
        try (Connection conn = getConnection()) {
            return conn != null && !conn.isClosed();
        } catch (SQLException e) {
            return false;
        }
    }

    private static String getSetting(String key, String fallback) {
        String prop = System.getProperty(key);
        if (prop != null && !prop.isEmpty()) {
            return prop;
        }
        String env = System.getenv(key);
        if (env != null) {
            return env;
        }
        return fallback;
    }
}
