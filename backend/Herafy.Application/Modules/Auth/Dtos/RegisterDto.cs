using System.ComponentModel.DataAnnotations;
using Herafy.Domain.Constants;

namespace Herafy.Application.Modules.Auth.Dtos;

public class RegisterDto
{
    [Required]
    [MaxLength(150)]
    public string FullName { get; set; } = string.Empty;

    [Required]
    public string PhoneNumber { get; set; } = string.Empty;

    [Required]
    public string Password { get; set; } = string.Empty;

    [Required]
    [AllowedValues(AppRoles.Client, AppRoles.Provider, ErrorMessage = "Role must be Client or Provider.")]
    public string Role { get; set; } = string.Empty;
}

