namespace Herafy.Domain.Entities.Estimations;

public class CostEstimation
{
    public int Id { get; set; }
    public string ClientId { get; set; } = string.Empty;
    public int ApartmentId { get; set; }
    public int? ProviderProfileId { get; set; }
    public decimal AverageTotalCost { get; set; }
    public string? BreakdownJson { get; set; }
    public DateTime PricingUpdatedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ApplicationUser Client { get; set; } = null!;
    public Apartment Apartment { get; set; } = null!;
    public ProviderProfile? ProviderProfile { get; set; }
}