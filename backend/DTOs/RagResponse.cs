namespace TCMS.Backend.DTOs;

public class RagResponse
{
    public string Suggestion { get; set; } = string.Empty;

    public List<string> Sources { get; set; } = new();

    public bool IsMock { get; set; }
}