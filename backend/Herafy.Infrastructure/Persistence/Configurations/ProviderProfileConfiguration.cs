namespace Herafy.Infrastructure.Persistence.Configurations;

public class ProviderProfileConfiguration : IEntityTypeConfiguration<ProviderProfile>
{
    public void Configure(EntityTypeBuilder<ProviderProfile> builder)
    {
        builder.ToTable(t =>
            t.HasCheckConstraint(
                "CK_ProviderProfiles_YearsOfExperience",
                "[YearsOfExperience] >= 0 AND [YearsOfExperience] <= 60"));

        builder.HasKey(p => p.Id);

        builder.Property(p => p.UserId)
            .IsRequired();

        builder.Property(p => p.Type)
            .IsRequired();

        builder.Property(p => p.BusinessName)
            .IsRequired()
            .HasMaxLength(150);

        builder.Property(p => p.LogoKey)
            .HasMaxLength(500);

        builder.Property(p => p.Description)
            .HasMaxLength(1000);

        builder.Property(p => p.NationalIdKey)
            .HasMaxLength(500);

        builder.Property(p => p.CommercialRegisterKey)
            .HasMaxLength(500);

        builder.Property(p => p.TaxCardKey)
            .HasMaxLength(500);

        builder.Property(p => p.VerificationStatus)
            .IsRequired();

        builder.Property(p => p.VerificationRejectionReason)
            .HasMaxLength(500);

        builder.Property(p => p.IsActive)
            .HasDefaultValue(true);

        builder.Property(p => p.CreatedAt)
            .IsRequired();

        builder.HasOne(p => p.User)
            .WithOne(u => u.ProviderProfile)
            .HasForeignKey<ProviderProfile>(p => p.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(p => p.City)
            .WithMany()
            .HasForeignKey(p => p.CityId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(p => p.VerificationReviewedBy)
            .WithMany()
            .HasForeignKey(p => p.VerificationReviewedById)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(p => p.UserId)
            .IsUnique();

        builder.HasIndex(p => new { p.VerificationStatus, p.IsActive });
        builder.HasIndex(p => p.CityId);
    }
}