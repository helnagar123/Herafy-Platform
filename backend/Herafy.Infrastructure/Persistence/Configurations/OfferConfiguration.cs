namespace Herafy.Infrastructure.Persistence.Configurations;

public class OfferConfiguration : IEntityTypeConfiguration<Offer>
{
    public void Configure(EntityTypeBuilder<Offer> builder)
    {
        builder.ToTable(t =>
        {
            t.HasCheckConstraint("CK_Offers_TotalPrice", "[TotalPrice] > 0");
            t.HasCheckConstraint("CK_Offers_LaborCost", "[LaborCost] IS NULL OR [LaborCost] >= 0");
            t.HasCheckConstraint("CK_Offers_EstimatedDurationDays", "[EstimatedDurationDays] IS NULL OR [EstimatedDurationDays] > 0");
        });

        builder.HasKey(o => o.Id);

        builder.Property(o => o.TotalPrice)
            .HasPrecision(18, 2)
            .IsRequired();

        builder.Property(o => o.LaborCost)
            .HasPrecision(18, 2);

        builder.Property(o => o.Description)
            .HasMaxLength(2000);

        builder.Property(o => o.Notes)
            .HasMaxLength(1000);

        builder.Property(o => o.Status)
            .IsRequired();

        builder.Property(o => o.CreatedAt)
            .IsRequired();

        builder.Property(o => o.ExpiresAt)
            .IsRequired();

        builder.HasOne(o => o.ServiceRequest)
            .WithMany(sr => sr.Offers)
            .HasForeignKey(o => o.ServiceRequestId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(o => o.ProviderProfile)
            .WithMany()
            .HasForeignKey(o => o.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(o => new { o.ServiceRequestId, o.Status });
        builder.HasIndex(o => o.ProviderProfileId);
        builder.HasIndex(o => o.ExpiresAt);
    }
}