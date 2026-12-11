using Microsoft.AspNetCore.Identity;
using Microsoft.Data.SqlClient;

namespace TCMS.Backend.Data;

public class DatabaseSeeder
{
	private readonly DatabaseConnection _database;

	public DatabaseSeeder(DatabaseConnection database)
	{
		_database = database;
	}

	public async Task SeedAsync()
	{
		await EnsureDatabaseExistsAsync();
		await EnsureTablesExistAsync();
		await SeedEmployeesAsync();
		await SeedCustomersAsync();
	}

	// 1) Create the database if it does not exist
	private async Task EnsureDatabaseExistsAsync()
	{
		await using var connection =
			_database.CreateMasterConnection();

		await connection.OpenAsync();

		using var command = connection.CreateCommand();

		command.CommandText = @"
            IF DB_ID(@db) IS NULL
            BEGIN
                DECLARE @sql NVARCHAR(MAX) =
                    N'CREATE DATABASE ' + QUOTENAME(@db);
                EXEC (@sql);
            END";

		command.Parameters.AddWithValue(
			"@db", _database.DatabaseName);

		await command.ExecuteNonQueryAsync();
	}

	// 2) Create the tables if they do not exist
	//    (same structure as schema.sql, no "GO" needed)
	private async Task EnsureTablesExistAsync()
	{
		string[] statements =
		{
			@"IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
              CREATE TABLE dbo.Customers (
                  Id           INT IDENTITY(1,1) PRIMARY KEY,
                  FullName     NVARCHAR(100) NOT NULL,
                  PhoneNumber  NVARCHAR(11)  NOT NULL UNIQUE,
                  PasswordHash NVARCHAR(255) NOT NULL
              );",

			@"IF OBJECT_ID(N'dbo.Employees', N'U') IS NULL
              CREATE TABLE dbo.Employees (
                  Id         INT IDENTITY(1,1) PRIMARY KEY,
                  FullName   NVARCHAR(100) NOT NULL,
                  NationalId NVARCHAR(14)  NOT NULL UNIQUE
              );",

			@"IF OBJECT_ID(N'dbo.Complaints', N'U') IS NULL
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
              );",

			@"IF OBJECT_ID(N'dbo.ComplaintHistory', N'U') IS NULL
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
              );"
		};

		await using var connection =
			_database.CreateConnection();

		await connection.OpenAsync();

		foreach (var sql in statements)
		{
			using var command = connection.CreateCommand();
			command.CommandText = sql;
			await command.ExecuteNonQueryAsync();
		}
	}

	// 3) Demo employees
	private async Task SeedEmployeesAsync()
	{
		var employees = new[]
		{
			new { Name = "Ahmed Ali",    NationalId = "00000000000001" },
			new { Name = "Sara Hassan",  NationalId = "00000000000002" },
			new { Name = "Mohamed Omar", NationalId = "00000000000003" }
		};

		await using var connection =
			_database.CreateConnection();

		await connection.OpenAsync();

		foreach (var employee in employees)
		{
			using var command = connection.CreateCommand();

			command.CommandText = @"
                IF NOT EXISTS (
                    SELECT 1 FROM Employees
                    WHERE NationalId = @nationalId)
                BEGIN
                    INSERT INTO Employees (FullName, NationalId)
                    VALUES (@name, @nationalId);
                END";

			command.Parameters.AddWithValue(
				"@name", employee.Name);

			command.Parameters.AddWithValue(
				"@nationalId", employee.NationalId);

			await command.ExecuteNonQueryAsync();
		}
	}

	// 4) Demo customers
	private async Task SeedCustomersAsync()
	{
		var hasher = new PasswordHasher<string>();

		var customers = new[]
		{
			new
			{
				Name = "Omar Ahmed",
				Phone = "01000000001",
				Password = "Test1234"
			},
			new
			{
				Name = "Mariam Ali",
				Phone = "01000000002",
				Password = "Test1234"
			}
		};

		await using var connection =
			_database.CreateConnection();

		await connection.OpenAsync();

		foreach (var customer in customers)
		{
			string hash = hasher.HashPassword(
				customer.Phone,
				customer.Password);

			using var command = connection.CreateCommand();

			command.CommandText = @"
                IF NOT EXISTS (
                    SELECT 1 FROM Customers
                    WHERE PhoneNumber = @phone)
                BEGIN
                    INSERT INTO Customers
                        (FullName, PhoneNumber, PasswordHash)
                    VALUES
                        (@name, @phone, @password);
                END";

			command.Parameters.AddWithValue(
				"@name", customer.Name);

			command.Parameters.AddWithValue(
				"@phone", customer.Phone);

			command.Parameters.AddWithValue(
				"@password", hash);

			await command.ExecuteNonQueryAsync();
		}
	}
}
