namespace Herafy.Infrastructure.Persistence.Configurations;

public class ServiceRequestConfiguration : IEntityTypeConfiguration<ServiceRequest>
{
    public void Configure(EntityTypeBuilder<ServiceRequest> builder)
    {
        builder.ToTable(t =>
            t.HasCheckConstraint(
                "CK_ServiceRequests_Budget",
                "[Budget] IS NULL OR [Budget] >= 0"));

        builder.HasKey(sr => sr.Id);

        builder.Property(sr => sr.ClientId)
            .IsRequired();

        builder.Property(sr => sr.Type)
            .IsRequired();

        builder.Property(sr => sr.Title)
            .IsRequired()
            .HasMaxLength(150);

        builder.Property(sr => sr.Description)
            .IsRequired()
            .HasMaxLength(2000);

        builder.Property(sr => sr.Budget)
            .HasPrecision(18, 2);

        builder.Property(sr => sr.Status)
            .IsRequired();

        builder.Property(sr => sr.CreatedAt)
            .IsRequired();

        builder.HasOne(sr => sr.Client)
            .WithMany()
            .HasForeignKey(sr => sr.ClientId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(sr => sr.TargetProvider)
            .WithMany()
            .HasForeignKey(sr => sr.TargetProviderId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(sr => sr.Service)
            .WithMany()
            .HasForeignKey(sr => sr.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(sr => sr.City)
            .WithMany()
            .HasForeignKey(sr => sr.CityId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(sr => sr.Apartment)
            .WithMany()
            .HasForeignKey(sr => sr.ApartmentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(sr => sr.ClientId);
        builder.HasIndex(sr => sr.TargetProviderId);
        builder.HasIndex(sr => new { sr.Status, sr.ServiceId, sr.CityId });
        builder.HasIndex(sr => sr.CreatedAt);
    }
}