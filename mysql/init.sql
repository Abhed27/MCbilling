CREATE DATABASE IF NOT EXISTS billing_db;

USE billing_db;

CREATE TABLE IF NOT EXISTS bills (
    id INT AUTO_INCREMENT PRIMARY KEY,
    item VARCHAR(100),
    price INT,
    quantity INT,
    total INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('admin','cashier','manager','cleaner','assistant') DEFAULT 'cashier',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Default accounts (admin and one cashier)
INSERT INTO users (username, password, full_name, role) VALUES
('admin',   'admin123',   'System Administrator', 'admin'),
('cashier', 'cashier123', 'Default Cashier',       'cashier');


