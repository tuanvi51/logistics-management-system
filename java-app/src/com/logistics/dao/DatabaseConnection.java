package com.logistics.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
    private static DatabaseConnection instance;
    private Connection connection;

    private DatabaseConnection() {
        // Private constructor for Singleton
    }

    public static synchronized DatabaseConnection getInstance() {
        if (instance == null) {
            instance = new DatabaseConnection();
        }
        return instance;
    }

    public Connection getConnection() {
        return this.connection;
    }

    public synchronized void connect(String host, String port, String dbName, String user, String password) throws SQLException {
        if (this.connection != null && !this.connection.isClosed()) {
            try {
                this.connection.close();
            } catch (SQLException e) {
                // Ignore closing error
            }
        }
        
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("PostgreSQL JDBC Driver not found in classpath.", e);
        }

        String url = String.format("jdbc:postgresql://%s:%s/%s", host, port, dbName);
        this.connection = DriverManager.getConnection(url, user, password);
    }

    public synchronized void disconnect() {
        try {
            if (this.connection != null && !this.connection.isClosed()) {
                this.connection.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            this.connection = null;
        }
    }
}
