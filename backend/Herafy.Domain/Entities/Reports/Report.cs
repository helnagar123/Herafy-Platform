namespace Herafy.Domain.Entities.Reports;

public class Report
{
    public int Id { get; set; }
    public string ReporterId { get; set; } = string.Empty;
    public string ReportedUserId { get; set; } = string.Empty;
    public int? BookingId { get; set; }
    public string Description { get; set; } = string.Empty;
    public ReportStatus Status { get; set; } = ReportStatus.Open;
    public string? AdminNotes { get; set; }
    public string? ResolvedByAdminId { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? ResolvedAt { get; set; }

    public ApplicationUser Reporter { get; set; } = null!;
    public ApplicationUser ReportedUser { get; set; } = null!;
    public Booking? Booking { get; set; }
    public ApplicationUser? ResolvedByAdmin { get; set; }
}