namespace Herafy.Application.Modules.Auth.DTOs;

public class RegisterDto
{
    [Required]
    [MaxLength(150)]
    public string FullName { get; set; } = string.Empty;

    [Required]
    [EmailAddress]
    [MaxLength(256)]
    public string Email { get; set; } = string.Empty;

    [Required]
    public string PhoneNumber { get; set; } = string.Empty;

    [Required]
    public string Password { get; set; } = string.Empty;

    [Required]
    [AllowedValues(Roles.Customer, Roles.Craftsman, ErrorMessage = "Role must be Customer or Craftsman.")]
    public string Role { get; set; } = string.Empty;
}
