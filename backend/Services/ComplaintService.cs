using Microsoft.Data.SqlClient;
using TCMS.Backend.Data;
using TCMS.Backend.DTOs;
using TCMS.Backend.Models;

namespace TCMS.Backend.Services;

public class ComplaintService
{
    private readonly DatabaseConnection _database;

    public ComplaintService(DatabaseConnection database)
    {
        _database = database;
    }

    // Create Complaint
    public async Task<int> CreateComplaintAsync(
        int customerId,
        CreateComplaintRequest request)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        await using var transaction =
            (SqlTransaction)await connection.BeginTransactionAsync();

        using var command = connection.CreateCommand();

        command.Transaction = transaction;

        // OUTPUT INSERTED.Id replaces MySQL's LastInsertedId
        command.CommandText = @"
            INSERT INTO Complaints
                (CustomerId, Category, Description, Status)
            OUTPUT INSERTED.Id
            VALUES
                (@customerId, @category, @description, 'Pending');";

        command.Parameters.AddWithValue(
            "@customerId", customerId);

        command.Parameters.AddWithValue(
            "@category", request.Category);

        command.Parameters.AddWithValue(
            "@description", request.Description.Trim());

        int complaintId = Convert.ToInt32(
            await command.ExecuteScalarAsync());

        // Record initial status
        using var historyCommand =
            connection.CreateCommand();

        historyCommand.Transaction = transaction;

        historyCommand.CommandText = @"
            INSERT INTO ComplaintHistory
                (ComplaintId, Status, Notes)
            VALUES
                (@complaintId, 'Pending', 'Complaint submitted');";

        historyCommand.Parameters.AddWithValue(
            "@complaintId", complaintId);

        await historyCommand.ExecuteNonQueryAsync();

        await transaction.CommitAsync();

        return complaintId;
    }

    // Get Customer Complaints
    public async Task<List<Complaint>> GetCustomerComplaintsAsync(
        int customerId)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT *
            FROM Complaints
            WHERE CustomerId = @customerId
            ORDER BY CreatedAt DESC, Id DESC;";

        command.Parameters.AddWithValue(
            "@customerId", customerId);

        await using var reader =
            await command.ExecuteReaderAsync();

        var complaints = new List<Complaint>();

        while (await reader.ReadAsync())
        {
            complaints.Add(MapComplaint(reader));
        }

        return complaints;
    }

    // Get All Complaints - Employee
    public async Task<List<Complaint>> GetAllComplaintsAsync()
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT *
            FROM Complaints
            ORDER BY CreatedAt DESC, Id DESC;";

        await using var reader =
            await command.ExecuteReaderAsync();

        var complaints = new List<Complaint>();

        while (await reader.ReadAsync())
        {
            complaints.Add(MapComplaint(reader));
        }

        return complaints;
    }

    // Get Complaint By ID
    public async Task<Complaint?> GetComplaintByIdAsync(int id)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT *
            FROM Complaints
            WHERE Id = @id;";

        command.Parameters.AddWithValue("@id", id);

        await using var reader =
            await command.ExecuteReaderAsync();

        if (!await reader.ReadAsync())
            return null;

        return MapComplaint(reader);
    }

    // SqlDataReader has no GetInt32("Name") overloads,
    // so these helpers read by column name via GetOrdinal.
    private static int GetInt(SqlDataReader reader, string column)
    {
        return reader.GetInt32(reader.GetOrdinal(column));
    }

    private static int? GetNullableInt(
        SqlDataReader reader, string column)
    {
        int ordinal = reader.GetOrdinal(column);
        return reader.IsDBNull(ordinal)
            ? null
            : reader.GetInt32(ordinal);
    }

    private static string GetString(
        SqlDataReader reader, string column)
    {
        return reader.GetString(reader.GetOrdinal(column));
    }

    private static string? GetNullableString(
        SqlDataReader reader, string column)
    {
        int ordinal = reader.GetOrdinal(column);
        return reader.IsDBNull(ordinal)
            ? null
            : reader.GetString(ordinal);
    }

    private static DateTime GetDate(
        SqlDataReader reader, string column)
    {
        return reader.GetDateTime(reader.GetOrdinal(column));
    }

    // Map Database Row to Complaint Object
    private static Complaint MapComplaint(
        SqlDataReader reader)
    {
        return new Complaint
        {
            Id = GetInt(reader, "Id"),

            CustomerId = GetInt(reader, "CustomerId"),

            EmployeeId = GetNullableInt(reader, "EmployeeId"),

            Category = GetString(reader, "Category"),

            Description = GetString(reader, "Description"),

            Status = GetString(reader, "Status"),

            Resolution = GetNullableString(reader, "Resolution"),

            CreatedAt = GetDate(reader, "CreatedAt"),

            UpdatedAt = GetDate(reader, "UpdatedAt")
        };
    }

    public async Task<string> UpdateComplaintStatusAsync(
        int complaintId,
        int employeeId,
        UpdateComplaintStatusRequest request)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        await using var transaction =
            (SqlTransaction)await connection.BeginTransactionAsync();

        // Get current complaint status
        // WITH (UPDLOCK, ROWLOCK) replaces MySQL's FOR UPDATE
        using var checkCommand = connection.CreateCommand();

        checkCommand.Transaction = transaction;

        checkCommand.CommandText = @"
            SELECT Status, EmployeeId
            FROM Complaints WITH (UPDLOCK, ROWLOCK)
            WHERE Id = @id;";

        checkCommand.Parameters.AddWithValue(
            "@id", complaintId);

        string currentStatus;
        int? assignedEmployeeId;

        await using (var reader =
            await checkCommand.ExecuteReaderAsync())
        {
            if (!await reader.ReadAsync())
                return "NotFound";

            currentStatus = GetString(reader, "Status");

            assignedEmployeeId =
                GetNullableInt(reader, "EmployeeId");
        }

        // Check employee assignment
        if (assignedEmployeeId.HasValue &&
            assignedEmployeeId.Value != employeeId)
        {
            return "Forbidden";
        }

        // Validate status transition
        bool validTransition =
            (currentStatus == "Pending" &&
             request.Status == "InProgress")
            ||
            (currentStatus == "InProgress" &&
             request.Status == "Resolved");

        if (!validTransition)
            return "InvalidTransition";

        // Resolution is required when closing a complaint
        if (request.Status == "Resolved" &&
            string.IsNullOrWhiteSpace(request.Resolution))
        {
            return "ResolutionRequired";
        }

        // Update complaint
        using var updateCommand = connection.CreateCommand();

        updateCommand.Transaction = transaction;

        updateCommand.CommandText = @"
            UPDATE Complaints
            SET Status = @status,
                EmployeeId = @employeeId,
                Resolution = @resolution,
                UpdatedAt = SYSDATETIME()
            WHERE Id = @id;";

        updateCommand.Parameters.AddWithValue(
            "@status", request.Status);

        updateCommand.Parameters.AddWithValue(
            "@employeeId", employeeId);

        updateCommand.Parameters.AddWithValue(
            "@resolution",
            request.Status == "Resolved"
                ? (object)request.Resolution!.Trim()
                : DBNull.Value);

        updateCommand.Parameters.AddWithValue(
            "@id", complaintId);

        await updateCommand.ExecuteNonQueryAsync();

        // Record status history
        using var historyCommand =
            connection.CreateCommand();

        historyCommand.Transaction = transaction;

        historyCommand.CommandText = @"
            INSERT INTO ComplaintHistory
                (ComplaintId, EmployeeId, Status, Notes)
            VALUES
                (@complaintId, @employeeId, @status, @notes);";

        historyCommand.Parameters.AddWithValue(
            "@complaintId", complaintId);

        historyCommand.Parameters.AddWithValue(
            "@employeeId", employeeId);

        historyCommand.Parameters.AddWithValue(
            "@status", request.Status);

        historyCommand.Parameters.AddWithValue(
            "@notes",
            (object?)request.Notes ?? DBNull.Value);

        await historyCommand.ExecuteNonQueryAsync();

        await transaction.CommitAsync();

        return "Success";
    }

    public async Task<List<ComplaintHistory>>
        GetComplaintHistoryAsync(int complaintId)
    {
        await using var connection =
            _database.CreateConnection();

        await connection.OpenAsync();

        using var command = connection.CreateCommand();

        command.CommandText = @"
            SELECT *
            FROM ComplaintHistory
            WHERE ComplaintId = @complaintId
            ORDER BY UpdatedAt ASC, Id ASC;";

        command.Parameters.AddWithValue(
            "@complaintId", complaintId);

        await using var reader =
            await command.ExecuteReaderAsync();

        var history = new List<ComplaintHistory>();

        while (await reader.ReadAsync())
        {
            history.Add(new ComplaintHistory
            {
                Id = GetInt(reader, "Id"),

                ComplaintId = GetInt(reader, "ComplaintId"),

                EmployeeId = GetNullableInt(reader, "EmployeeId"),

                Status = GetString(reader, "Status"),

                Notes = GetNullableString(reader, "Notes"),

                UpdatedAt = GetDate(reader, "UpdatedAt")
            });
        }

        return history;
    }
}
