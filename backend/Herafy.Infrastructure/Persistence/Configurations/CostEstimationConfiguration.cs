namespace Herafy.Infrastructure.Persistence.Configurations;

public class CostEstimationConfiguration : IEntityTypeConfiguration<CostEstimation>
{
    public void Configure(EntityTypeBuilder<CostEstimation> builder)
    {
        builder.ToTable(t =>
            t.HasCheckConstraint(
                "CK_CostEstimations_AverageTotalCost",
                "[AverageTotalCost] >= 0"));

        builder.HasKey(ce => ce.Id);

        builder.Property(ce => ce.ClientId)
            .IsRequired();

        builder.Property(ce => ce.AverageTotalCost)
            .HasPrecision(18, 2)
            .IsRequired();

        builder.Property(ce => ce.PricingUpdatedAt)
            .IsRequired();

        builder.Property(ce => ce.CreatedAt)
            .IsRequired();

        builder.HasOne(ce => ce.Client)
            .WithMany()
            .HasForeignKey(ce => ce.ClientId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(ce => ce.Apartment)
            .WithMany(a => a.CostEstimations)
            .HasForeignKey(ce => ce.ApartmentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(ce => ce.ProviderProfile)
            .WithMany()
            .HasForeignKey(ce => ce.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(ce => ce.ClientId);
        builder.HasIndex(ce => ce.ApartmentId);
    }
}