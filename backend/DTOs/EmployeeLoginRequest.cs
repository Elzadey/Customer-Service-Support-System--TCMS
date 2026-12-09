using System.ComponentModel.DataAnnotations;

namespace TCMS.Backend.DTOs;

public class EmployeeLoginRequest
{
    [Required]
    [RegularExpression(@"^[0-9]{14}$")]
    public string NationalId { get; set; } = string.Empty;
}