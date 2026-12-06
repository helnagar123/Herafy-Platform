namespace Herafy.Domain.Entities.Providers;

public class ProviderServiceArea
{
    public int ProviderProfileId { get; set; }
    public int LocationId { get; set; }

    public ProviderProfile ProviderProfile { get; set; } = null!;
    public Location Location { get; set; } = null!;
}