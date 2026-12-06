namespace Herafy.Domain.Entities.Apartments;

public class Apartment
{
    public int Id { get; set; }
    public string ClientId { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public int CityId { get; set; }
    public decimal TotalArea { get; set; }
    public int RoomsCount { get; set; }
    public int BathroomsCount { get; set; }
    public int FloorNumber { get; set; }
    public ApartmentCondition CurrentCondition { get; set; }
    public FinishingLevel TargetFinishingLevel { get; set; }
    public string? ImageKeys { get; set; }

    public ApplicationUser Client { get; set; } = null!;
    public Location City { get; set; } = null!;
    public ICollection<CostEstimation> CostEstimations { get; set; } = [];
}