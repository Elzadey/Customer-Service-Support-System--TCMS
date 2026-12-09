using Microsoft.AspNetCore.Mvc;
using TCMS.Backend.Data;

namespace TCMS.Backend.Controllers;

[ApiController]
[Route("api/health")]
public class HealthController : ControllerBase
{
	private readonly DatabaseConnection _database;

	public HealthController(DatabaseConnection database)
	{
		_database = database;
	}

	[HttpGet]
	public async Task<IActionResult> Check()
	{
		try
		{
			await using var connection =
				_database.CreateConnection();

			await connection.OpenAsync();

			return Ok(new
			{
				status = "Running",
				database = "Connected"
			});
		}
		catch
		{
			return StatusCode(503, new
			{
				status = "Unavailable",
				database = "Connection failed"
			});
		}
	}
}