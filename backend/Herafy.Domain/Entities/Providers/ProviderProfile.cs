namespace Herafy.Domain.Entities.Providers;

public class ProviderProfile
{
    public int Id { get; set; }
    public string UserId { get; set; } = string.Empty;
    public ProviderType Type { get; set; }
    public string BusinessName { get; set; } = string.Empty;
    public string? LogoKey { get; set; }
    public int CityId { get; set; }
    public int YearsOfExperience { get; set; }
    public string? Description { get; set; }
    public string? NationalIdKey { get; set; }
    public string? CommercialRegisterKey { get; set; }
    public string? TaxCardKey { get; set; }
    public VerificationStatus VerificationStatus { get; set; } = VerificationStatus.NotSubmitted;
    public string? VerificationReviewedById { get; set; }
    public DateTime? VerificationReviewedAt { get; set; }
    public string? VerificationRejectionReason { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ApplicationUser User { get; set; } = null!;
    public Location City { get; set; } = null!;
    public ApplicationUser? VerificationReviewedBy { get; set; }
    public ICollection<ProviderService> ProviderServices { get; set; } = [];
    public ICollection<ProviderServiceArea> ServiceAreas { get; set; } = [];
    public ICollection<PortfolioProject> PortfolioProjects { get; set; } = [];
}