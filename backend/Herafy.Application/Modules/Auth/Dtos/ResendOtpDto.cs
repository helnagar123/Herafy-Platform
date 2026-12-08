using System.ComponentModel.DataAnnotations;

namespace Herafy.Application.Modules.Auth.Dtos;

public class ResendOtpDto
{
    [Required]
    public string PhoneNumber { get; set; } = string.Empty;
}

