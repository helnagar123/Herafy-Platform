namespace Herafy.Domain.Entities.Providers;

public class ProviderService
{
    public int Id { get; set; }
    public int ProviderProfileId { get; set; }
    public int ServiceId { get; set; }
    public PricingModel PricingModel { get; set; }
    public decimal? Price { get; set; }
    public string? UnitName { get; set; }

    public ProviderProfile ProviderProfile { get; set; } = null!;
    public Service Service { get; set; } = null!;
}