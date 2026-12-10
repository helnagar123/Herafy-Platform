using System.ComponentModel.DataAnnotations;

namespace Herafy.Application.Modules.Auth.DTOs;

public record ForgotPasswordDto
{
    [Required(ErrorMessage = "Email is required.")]
    [EmailAddress(ErrorMessage = "Invalid email format.")]
    public string Email { get; init; } = string.Empty;
}