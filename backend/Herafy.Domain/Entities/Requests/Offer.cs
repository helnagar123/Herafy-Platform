namespace Herafy.Domain.Entities.Requests;

public class Offer
{
    public int Id { get; set; }
    public int ServiceRequestId { get; set; }
    public int ProviderProfileId { get; set; }
    public decimal TotalPrice { get; set; }
    public decimal? LaborCost { get; set; }
    public bool MaterialsIncluded { get; set; }
    public int? EstimatedDurationDays { get; set; }
    public string? Description { get; set; }
    public string? Notes { get; set; }
    public OfferStatus Status { get; set; } = OfferStatus.Pending;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime ExpiresAt { get; set; }
    public DateTime? UpdatedAt { get; set; }

    public ServiceRequest ServiceRequest { get; set; } = null!;
    public ProviderProfile ProviderProfile { get; set; } = null!;
    public Booking? Booking { get; set; }
}