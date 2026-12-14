namespace Herafy.Domain.Entities.Requests;

public class ServiceRequest
{
    public int Id { get; set; }
    public string ClientId { get; set; } = string.Empty;
    public ServiceRequestType Type { get; set; }
    public int? TargetProviderId { get; set; }
    public int ServiceId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int CityId { get; set; }
    public decimal? Budget { get; set; }
    public DateTime? RequiredDate { get; set; }
    public int? ApartmentId { get; set; }
    public string? ImageKeys { get; set; }
    public DateTime? ExpiresAt { get; set; }
    public ServiceRequestStatus Status { get; set; } = ServiceRequestStatus.Open;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }

    public ApplicationUser Client { get; set; } = null!;
    public ProviderProfile? TargetProvider { get; set; }
    public Service Service { get; set; } = null!;
    public Location City { get; set; } = null!;
    public Apartment? Apartment { get; set; }
    public ICollection<Offer> Offers { get; set; } = [];
    public Booking? Booking { get; set; }
}