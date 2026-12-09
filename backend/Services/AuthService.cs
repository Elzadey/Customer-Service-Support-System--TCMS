using Microsoft.AspNetCore.Identity;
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