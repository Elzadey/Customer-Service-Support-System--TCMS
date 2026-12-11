-- TCMS Database Schema
-- SQL Server (Express 2019+)
-- Run in SSMS. Safe to run more than once.

IF DB_ID(N'TCMS') IS NULL
    CREATE DATABASE TCMS;
GO

USE TCMS;
GO

-- Customers

IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
CREATE TABLE dbo.Customers (
    Id           INT IDENTITY(1,1) PRIMARY KEY,
    FullName     NVARCHAR(100) NOT NULL,
    PhoneNumber  NVARCHAR(11)  NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL
);
GO

-- Employees

IF OBJECT_ID(N'dbo.Employees', N'U') IS NULL
CREATE TABLE dbo.Employees (
    Id         INT IDENTITY(1,1) PRIMARY KEY,
    FullName   NVARCHAR(100) NOT NULL,
    NationalId NVARCHAR(14)  NOT NULL UNIQUE
);
GO

-- Complaints
-- Note: MySQL's "ON UPDATE CURRENT_TIMESTAMP" has no equivalent here.
-- ComplaintService sets UpdatedAt explicitly in its UPDATE statement.

IF OBJECT_ID(N'dbo.Complaints', N'U') IS NULL
CREATE TABLE dbo.Complaints (
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    CustomerId  INT NOT NULL,
    EmployeeId  INT NULL,
    Category    NVARCHAR(50)  NOT NULL,
    Description NVARCHAR(MAX) NOT NULL,
    Status      NVARCHAR(20)  NOT NULL
        CONSTRAINT DF_Complaints_Status DEFAULT N'Pending'
        CONSTRAINT CK_Complaints_Status
            CHECK (Status IN (N'Pending', N'InProgress', N'Resolved')),
    Resolution  NVARCHAR(MAX) NULL,
    CreatedAt   DATETIME2 NOT NULL
        CONSTRAINT DF_Complaints_CreatedAt DEFAULT SYSDATETIME(),
    UpdatedAt   DATETIME2 NOT NULL
        CONSTRAINT DF_Complaints_UpdatedAt DEFAULT SYSDATETIME(),

    CONSTRAINT FK_Complaints_Customers
        FOREIGN KEY (CustomerId) REFERENCES dbo.Customers(Id),

    CONSTRAINT FK_Complaints_Employees
        FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(Id)
);
GO

-- Complaint History

IF OBJECT_ID(N'dbo.ComplaintHistory', N'U') IS NULL
CREATE TABLE dbo.ComplaintHistory (
    Id          INT IDENTITY(1,1) PRIMARY KEY,
    ComplaintId INT NOT NULL,
    EmployeeId  INT NULL,
    Status      NVARCHAR(20) NOT NULL
        CONSTRAINT CK_ComplaintHistory_Status
            CHECK (Status IN (N'Pending', N'InProgress', N'Resolved')),
    Notes       NVARCHAR(MAX) NULL,
    UpdatedAt   DATETIME2 NOT NULL
        CONSTRAINT DF_ComplaintHistory_UpdatedAt DEFAULT SYSDATETIME(),

    CONSTRAINT FK_ComplaintHistory_Complaints
        FOREIGN KEY (ComplaintId) REFERENCES dbo.Complaints(Id),

    CONSTRAINT FK_ComplaintHistory_Employees
        FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(Id)
);
GO

-- Demo Employees

INSERT INTO dbo.Employees (FullName, NationalId)
SELECT v.FullName, v.NationalId
FROM (VALUES
    (N'Ahmed Ali',    N'00000000000001'),
    (N'Sara Hassan',  N'00000000000002'),
    (N'Mohamed Omar', N'00000000000003')
) AS v (FullName, NationalId)
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.Employees e WHERE e.NationalId = v.NationalId
);
GO
