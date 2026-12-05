namespace Herafy.Domain.Entities.Auth;

public class ApplicationUser : IdentityUser
{
    public string FullName { get; set; } = string.Empty;
    public string? ProfilePictureKey { get; set; }
    public int? CityId { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Location? City { get; set; }
    public ProviderProfile? ProviderProfile { get; set; }
}