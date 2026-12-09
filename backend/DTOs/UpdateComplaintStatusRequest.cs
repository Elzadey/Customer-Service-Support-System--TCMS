using System.ComponentModel.DataAnnotations;

namespace TCMS.Backend.DTOs;

public class UpdateComplaintStatusRequest
{
    [Required]
    [RegularExpression(@"^(InProgress|Resolved)$")]
    public string Status { get; set; } = string.Empty;

    [StringLength(2000)]
    public string? Resolution { get; set; }

    [StringLength(1000)]
    public string? Notes { get; set; }
}