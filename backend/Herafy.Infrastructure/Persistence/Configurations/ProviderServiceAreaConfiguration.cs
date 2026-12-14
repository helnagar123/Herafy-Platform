namespace Herafy.Infrastructure.Persistence.Configurations;

public class ProviderServiceAreaConfiguration : IEntityTypeConfiguration<ProviderServiceArea>
{
    public void Configure(EntityTypeBuilder<ProviderServiceArea> builder)
    {
        builder.HasKey(psa => new { psa.ProviderProfileId, psa.LocationId });

        builder.HasOne(psa => psa.ProviderProfile)
            .WithMany(p => p.ServiceAreas)
            .HasForeignKey(psa => psa.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(psa => psa.Location)
            .WithMany()
            .HasForeignKey(psa => psa.LocationId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}