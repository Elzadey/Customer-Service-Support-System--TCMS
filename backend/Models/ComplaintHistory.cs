namespace TCMS.Backend.Models;

public class ComplaintHistory
{
    public int Id { get; set; }

    public int ComplaintId { get; set; }

    public int? EmployeeId { get; set; }

    public string Status { get; set; } = string.Empty;

    public string? Notes { get; set; }

    public DateTime UpdatedAt { get; set; }
}