namespace Herafy.Domain.Entities.Bookings;

public class Booking
{
    public int Id { get; set; }
    public int ServiceRequestId { get; set; }
    public int? OfferId { get; set; }
    public string? Terms { get; set; }
    public DateTime? StartDate { get; set; }
    public DateTime? ClientConfirmedAt { get; set; }
    public DateTime? ProviderConfirmedAt { get; set; }
    public DateTime? CancelledAt { get; set; }
    public string? CancelledById { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ServiceRequest ServiceRequest { get; set; } = null!;
    public Offer? Offer { get; set; }
    public ApplicationUser? CancelledBy { get; set; }
    public Review? Review { get; set; }
}