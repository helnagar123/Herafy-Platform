namespace Herafy.Domain.Entities.Catalog;

public class Service
{
    public int Id { get; set; }
    public string NameAr { get; set; } = string.Empty;
    public int? ParentId { get; set; }
    public string? Description { get; set; }
    public ServiceApprovalStatus ApprovalStatus { get; set; }
    public int? SuggestedByProviderId { get; set; }
    public bool IsActive { get; set; } = true;

    public Service? Parent { get; set; }
    public ICollection<Service> SubServices { get; set; } = [];
    public ProviderProfile? SuggestedByProvider { get; set; }
    public ICollection<ProviderService> ProviderServices { get; set; } = [];
}