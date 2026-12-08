using System.ComponentModel.DataAnnotations;

namespace Herafy.Application.Modules.Auth.Dtos;

public class VerifyOtpDto
{
    [Required]
    public string PhoneNumber { get; set; } = string.Empty;

    [Required]
    [RegularExpression(@"^\d{6}$", ErrorMessage = "Code must be 6 digits.")]
    public string Code { get; set; } = string.Empty;
}

