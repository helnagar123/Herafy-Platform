namespace Herafy.Domain.Entities.Bookings;

public class Review
{
    public int Id { get; set; }
    public int BookingId { get; set; }
    public int ProviderProfileId { get; set; }
    public int Rating { get; set; }
    public string? Comment { get; set; }
    public ReviewStatus Status { get; set; } = ReviewStatus.Visible;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Booking Booking { get; set; } = null!;
    public ProviderProfile ProviderProfile { get; set; } = null!;
}