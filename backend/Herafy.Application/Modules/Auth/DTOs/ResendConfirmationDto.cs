namespace Herafy.Application.Modules.Auth.DTOs;

public class ResendConfirmationDto
{
    [Required]
    [EmailAddress]
    [MaxLength(256)]
    public string Email { get; set; } = string.Empty;
}

