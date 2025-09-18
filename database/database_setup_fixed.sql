-- Create database
CREATE DATABASE momo_db;
USE momo_db;

-- Users table
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL
);

-- Transaction Categories
CREATE TABLE Transaction_Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL,
    description VARCHAR(255)
);

-- Transactions table
CREATE TABLE Transactions (
    transaction_id BIGINT PRIMARY KEY,
    amount DECIMAL(12,2) CHECK (amount > 0),
    transaction_date DATETIME NOT NULL,
    balance_after DECIMAL(12,2),
    fee DECIMAL(12,2) DEFAULT 0,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Transaction_Categories(category_id)
);

-- Junction table for many-to-many (Transaction Participants)
CREATE TABLE Transaction_Participants (
    transaction_id BIGINT,
    user_id INT,
    role ENUM('sender', 'receiver') NOT NULL,
    PRIMARY KEY (transaction_id, user_id, role),
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- System Logs
CREATE TABLE System_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id BIGINT,
    action VARCHAR(255),
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);

-- Insert sample Users
INSERT INTO Users (name, phone_number) VALUES
('Jane Smith', '250791111111'),
('Samuel Carter', '250792222222'),
('Test User A', '250793333333'),
('Test User B', '250794444444'),
('Test User C', '250795555555');

-- Insert sample Categories
INSERT INTO Transaction_Categories (category_name, description) VALUES
('Deposit', 'Money deposited into account'),
('Withdrawal', 'Money withdrawn from account'),
('Transfer', 'Money sent to another user'),
('Payment', 'Payment to merchant'),
('Airtime', 'Purchase of airtime');

-- Insert sample Transactions
INSERT INTO Transactions (transaction_id, amount, transaction_date, balance_after, fee, category_id) VALUES
(76662021700, 2000, '2024-05-10 16:30:51', 2000, 0, 1),
(73214484437, 1000, '2024-05-10 16:31:39', 1000, 0, 4),
(51732411227, 600, '2024-05-10 21:32:32', 400, 0, 4),
(17818959211, 2000, '2024-05-11 18:48:42', 38400, 0, 4),
(13913173274, 2000, '2024-05-12 11:41:28', 25280, 0, 5);

-- Insert Transaction Participants
INSERT INTO Transaction_Participants (transaction_id, user_id, role) VALUES
(76662021700, 1, 'receiver'),
(76662021700, 2, 'sender'),
(73214484437, 1, 'receiver'),
(73214484437, 2, 'sender'),
(51732411227, 2, 'receiver');

-- Insert System Logs
INSERT INTO System_Logs (transaction_id, action) VALUES
(76662021700, 'Parsed from SMS'),
(73214484437, 'Inserted into DB'),
(51732411227, 'Validated by system'),
(17818959211, 'Checked for fraud'),
(13913173274, 'Archived');

-- Add indexes and column comments to improve query performance and documentation
ALTER TABLE Users
    MODIFY phone_number VARCHAR(20) NOT NULL COMMENT 'E.164 phone number',
    ADD INDEX idx_users_phone (phone_number);

ALTER TABLE Transaction_Categories
    MODIFY category_name VARCHAR(50) NOT NULL COMMENT 'Category name (Deposit, Payment, ...)';

ALTER TABLE Transactions
    MODIFY amount DECIMAL(12,2) NOT NULL COMMENT 'Transaction amount (currency units)',
    MODIFY transaction_date DATETIME NOT NULL COMMENT 'Transaction timestamp',
    ADD INDEX idx_transactions_date (transaction_date),
    ADD INDEX idx_transactions_category (category_id);

-- Small safety: ensure indexes exist for join and lookup columns
ALTER TABLE Transaction_Participants
    ADD INDEX idx_participants_transaction (transaction_id),
    ADD INDEX idx_participants_user (user_id);


