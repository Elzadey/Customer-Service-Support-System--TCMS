using System.ComponentModel.DataAnnotations;

namespace TCMS.Backend.DTOs;

public class CustomerLoginRequest
{
    [Required]
    [RegularExpression(@"^01[0125][0-9]{8}$")]
    public string PhoneNumber { get; set; } = string.Empty;

    [Required]
    public string Password { get; set; } = string.Empty;
}