namespace Herafy.Infrastructure.Persistence.Configurations;

public class ProviderServiceConfiguration : IEntityTypeConfiguration<ProviderService>
{
    public void Configure(EntityTypeBuilder<ProviderService> builder)
    {
        builder.ToTable(t =>
            t.HasCheckConstraint(
                "CK_ProviderServices_Price",
                "[Price] IS NULL OR [Price] >= 0"));

        builder.HasKey(ps => ps.Id);

        builder.Property(ps => ps.PricingModel)
            .IsRequired();

        builder.Property(ps => ps.Price)
            .HasPrecision(18, 2);

        builder.Property(ps => ps.UnitName)
            .HasMaxLength(50);

        builder.HasOne(ps => ps.ProviderProfile)
            .WithMany(p => p.ProviderServices)
            .HasForeignKey(ps => ps.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(ps => ps.Service)
            .WithMany(s => s.ProviderServices)
            .HasForeignKey(ps => ps.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(ps => new { ps.ProviderProfileId, ps.ServiceId })
            .IsUnique();
    }
}