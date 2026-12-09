namespace TCMS.Backend.DTOs;

public class RagRequest
{
    public int ComplaintId { get; set; }

    public string Category { get; set; } = string.Empty;

    public string Description { get; set; } = string.Empty;
}