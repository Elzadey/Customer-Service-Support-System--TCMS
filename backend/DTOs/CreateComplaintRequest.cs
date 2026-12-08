using System.ComponentModel.DataAnnotations;

namespace TCMS.Backend.DTOs;

public class CreateComplaintRequest
{
    [Required]
    [RegularExpression(
        @"^(Internet|Billing|Network|TechnicalSupport|Other)$")]
    public string Category { get; set; } = string.Empty;

    [Required]
    [StringLength(2000, MinimumLength = 5)]
    public string Description { get; set; } = string.Empty;
}