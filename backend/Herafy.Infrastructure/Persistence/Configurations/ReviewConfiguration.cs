namespace Herafy.Infrastructure.Persistence.Configurations;

public class ReviewConfiguration : IEntityTypeConfiguration<Review>
{
    public void Configure(EntityTypeBuilder<Review> builder)
    {
        builder.ToTable(t =>
            t.HasCheckConstraint(
                "CK_Reviews_Rating",
                "[Rating] >= 1 AND [Rating] <= 5"));

        builder.HasKey(r => r.Id);

        builder.Property(r => r.Rating)
            .IsRequired();

        builder.Property(r => r.Comment)
            .HasMaxLength(1000);

        builder.Property(r => r.Status)
            .IsRequired();

        builder.Property(r => r.CreatedAt)
            .IsRequired();

        builder.HasOne(r => r.Booking)
            .WithOne(b => b.Review)
            .HasForeignKey<Review>(r => r.BookingId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(r => r.ProviderProfile)
            .WithMany()
            .HasForeignKey(r => r.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(r => r.BookingId)
            .IsUnique();

        builder.HasIndex(r => r.ProviderProfileId);
    }
}