namespace TCMS.Backend.Models;

public class Complaint
{
    public int Id { get; set; }

    public int CustomerId { get; set; }

    public int? EmployeeId { get; set; }

    public string Category { get; set; } = string.Empty;

    public string Description { get; set; } = string.Empty;

    public string Status { get; set; } = "Pending";

    public string? Resolution { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }
}