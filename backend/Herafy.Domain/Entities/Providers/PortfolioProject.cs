namespace Herafy.Domain.Entities.Providers;

public class PortfolioProject
{
    public int Id { get; set; }
    public int ProviderProfileId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int ServiceId { get; set; }
    public int CityId { get; set; }
    public string? ImageKeys { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ProviderProfile ProviderProfile { get; set; } = null!;
    public Service Service { get; set; } = null!;
    public Location City { get; set; } = null!;
}