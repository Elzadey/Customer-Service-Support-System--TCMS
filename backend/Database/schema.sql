-- TCMS Database Schema
-- MySQL 8.0+

CREATE DATABASE IF NOT EXISTS tcms
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE tcms;

-- Customers

CREATE TABLE IF NOT EXISTS Customers (
    Id INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(11) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL
);

-- Employees

CREATE TABLE IF NOT EXISTS Employees (
    Id INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    NationalId VARCHAR(14) NOT NULL UNIQUE
);

-- Complaints

CREATE TABLE IF NOT EXISTS Complaints (
    Id INT PRIMARY KEY AUTO_INCREMENT,
    CustomerId INT NOT NULL,
    EmployeeId INT NULL,
    Category VARCHAR(50) NOT NULL,
    Description TEXT NOT NULL,

    Status ENUM(
        'Pending',
        'InProgress',
        'Resolved'
    ) NOT NULL DEFAULT 'Pending',

    Resolution TEXT NULL,

    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,

    UpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (CustomerId)
        REFERENCES Customers(Id),

    FOREIGN KEY (EmployeeId)
        REFERENCES Employees(Id)
);

-- Complaint History

CREATE TABLE IF NOT EXISTS ComplaintHistory (
    Id INT PRIMARY KEY AUTO_INCREMENT,
    ComplaintId INT NOT NULL,
    EmployeeId INT NULL,

    Status ENUM(
        'Pending',
        'InProgress',
        'Resolved'
    ) NOT NULL,

    Notes TEXT NULL,

    UpdatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (ComplaintId)
        REFERENCES Complaints(Id),

    FOREIGN KEY (EmployeeId)
        REFERENCES Employees(Id)
);

-- Demo Employees

INSERT INTO Employees (FullName, NationalId)
VALUES
    ('Ahmed Ali', '00000000000001'),
    ('Sara Hassan', '00000000000002'),
    ('Mohamed Omar', '00000000000003')
ON DUPLICATE KEY UPDATE Id = Id;