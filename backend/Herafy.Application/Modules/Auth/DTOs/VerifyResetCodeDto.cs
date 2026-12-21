using System.ComponentModel.DataAnnotations;

namespace Herafy.Application.Modules.Auth.DTOs;

public record VerifyResetCodeDto
{
    [Required(ErrorMessage = "Email is required.")]
    [EmailAddress(ErrorMessage = "Invalid email format.")]
    public string Email { get; init; } = string.Empty;

    [Required(ErrorMessage = "Code is required.")]
    [RegularExpression(@"^\d{6}$", ErrorMessage = "Code must be 6 digits.")]
    public string Code { get; init; } = string.Empty;
}
