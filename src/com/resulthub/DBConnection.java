package com.resulthub;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    public static Connection getConnection() throws SQLException {

        String url = System.getenv("DB_URL");
        String user = System.getenv("DB_USER");
        String password = System.getenv("DB_PASSWORD");

        if (url == null || url.isEmpty()) {
            url = "jdbc:postgresql://localhost:5432/result_management";
        }

        if (user == null || user.isEmpty()) {
            user = "postgres";
        }

        if (password == null || password.isEmpty()) {
            password = "YOUR_LOCAL_POSTGRES_PASSWORD";
        }

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("PostgreSQL Driver not found!", e);
        }

        return DriverManager.getConnection(url, user, password);
    }
}