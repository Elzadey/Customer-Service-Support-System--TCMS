using Microsoft.AspNetCore.Identity;
using Microsoft.Data.SqlClient;
using TCMS.Backend.Data;
using TCMS.Backend.DTOs;

namespace TCMS.Backend.Services;

public class AuthService
{
    private readonly DatabaseConnection _database;
    private readonly TokenService _tokenService;

    private readonly PasswordHasher<string> _hasher = new();

    public AuthService(
        DatabaseConnection database,
        TokenService tokenService)
    {
        _database = database;
        _tokenService = tokenService;
    }

    // Customer Registration
    // Returns null if the phone number is already registered.
    public async Task<LoginResponse?> RegisterCustomerAsync(
        RegisterCustomerRequest request)
    {
        string fullName = request.FullName.Trim();
        string phone = request.PhoneNumber.Trim();

        // Must use the phone number as the "user" value,
        // same as CustomerLoginAsync does when verifying.
        string hash = _hasher.HashPassword(
            phone, request.Password);

        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            INSERT INTO Customers
                (FullName, PhoneNumber, PasswordHash)
            OUTPUT INSERTED.Id
            VALUES
                (@name, @phone, @password);";

        command.Parameters.AddWithValue("@name", fullName);
        command.Parameters.AddWithValue("@phone", phone);
        command.Parameters.AddWithValue("@password", hash);

        int id;

        try
        {
            id = Convert.ToInt32(
                await command.ExecuteScalarAsync());
        }
        catch (SqlException ex)
            when (ex.Number == 2627 || ex.Number == 2601)
        {
            // Unique constraint violation: phone already exists
            return null;
        }

        return new LoginResponse
        {
            Id = id,
            FullName = fullName,
            Role = "Customer",
            Token = _tokenService.GenerateToken(
                id, fullName, "Customer")
        };
    }

    // Customer Login
    public async Task<LoginResponse?> CustomerLoginAsync(
        CustomerLoginRequest request)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT Id, FullName, PasswordHash
            FROM Customers
            WHERE PhoneNumber = @phone";

        command.Parameters.AddWithValue(
            "@phone", request.PhoneNumber);

        await using var reader =
            await command.ExecuteReaderAsync();

        if (!await reader.ReadAsync())
            return null;

        int id = reader.GetInt32(0);
        string fullName = reader.GetString(1);
        string passwordHash = reader.GetString(2);

        var result = _hasher.VerifyHashedPassword(
            request.PhoneNumber,
            passwordHash,
            request.Password);

        if (result == PasswordVerificationResult.Failed)
            return null;

        return new LoginResponse
        {
            Id = id,
            FullName = fullName,
            Role = "Customer",
            Token = _tokenService.GenerateToken(
                id, fullName, "Customer")
        };
    }

    // Employee Login
    public async Task<LoginResponse?> EmployeeLoginAsync(
        EmployeeLoginRequest request)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT Id, FullName
            FROM Employees
            WHERE NationalId = @nationalId";

        command.Parameters.AddWithValue(
            "@nationalId", request.NationalId);

        await using var reader =
            await command.ExecuteReaderAsync();

        if (!await reader.ReadAsync())
            return null;

        int id = reader.GetInt32(0);
        string fullName = reader.GetString(1);

        return new LoginResponse
        {
            Id = id,
            FullName = fullName,
            Role = "Employee",
            Token = _tokenService.GenerateToken(
                id, fullName, "Employee")
        };
    }
}
