namespace Herafy.Infrastructure.Persistence.Configurations;

public class BookingConfiguration : IEntityTypeConfiguration<Booking>
{
    public void Configure(EntityTypeBuilder<Booking> builder)
    {
        builder.HasKey(b => b.Id);

        builder.Property(b => b.Terms)
            .HasMaxLength(2000);

        builder.Property(b => b.CreatedAt)
            .IsRequired();

        builder.HasOne(b => b.ServiceRequest)
            .WithOne(sr => sr.Booking)
            .HasForeignKey<Booking>(b => b.ServiceRequestId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(b => b.Offer)
            .WithOne(o => o.Booking)
            .HasForeignKey<Booking>(b => b.OfferId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(b => b.CancelledBy)
            .WithMany()
            .HasForeignKey(b => b.CancelledById)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(b => b.ServiceRequestId)
            .IsUnique();

        builder.HasIndex(b => b.OfferId)
            .IsUnique()
            .HasFilter("[OfferId] IS NOT NULL");
    }
}