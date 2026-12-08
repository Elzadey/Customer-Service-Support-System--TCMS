using Microsoft.AspNetCore.Identity;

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
                INSERT INTO Customers
                    (FullName, PhoneNumber, PasswordHash)
                VALUES
                    (@name, @phone, @password)
                ON DUPLICATE KEY UPDATE Id = Id;";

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