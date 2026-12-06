namespace Herafy.Infrastructure.Persistence.Configurations;

public class ApartmentConfiguration : IEntityTypeConfiguration<Apartment>
{
    public void Configure(EntityTypeBuilder<Apartment> builder)
    {
        builder.ToTable(t =>
        {
            t.HasCheckConstraint("CK_Apartments_TotalArea", "[TotalArea] > 0");
            t.HasCheckConstraint("CK_Apartments_RoomsCount", "[RoomsCount] >= 0");
            t.HasCheckConstraint("CK_Apartments_BathroomsCount", "[BathroomsCount] >= 0");
        });

        builder.HasKey(a => a.Id);

        builder.Property(a => a.ClientId)
            .IsRequired();

        builder.Property(a => a.Name)
            .IsRequired()
            .HasMaxLength(150);

        builder.Property(a => a.TotalArea)
            .HasPrecision(10, 2)
            .IsRequired();

        builder.Property(a => a.CurrentCondition)
            .IsRequired();

        builder.Property(a => a.TargetFinishingLevel)
            .IsRequired();

        builder.HasOne(a => a.Client)
            .WithMany()
            .HasForeignKey(a => a.ClientId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.City)
            .WithMany()
            .HasForeignKey(a => a.CityId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(a => a.ClientId);
        builder.HasIndex(a => a.CityId);
    }
}