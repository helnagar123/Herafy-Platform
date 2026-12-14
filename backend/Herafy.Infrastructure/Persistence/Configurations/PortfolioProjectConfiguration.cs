namespace Herafy.Infrastructure.Persistence.Configurations;

public class PortfolioProjectConfiguration : IEntityTypeConfiguration<PortfolioProject>
{
    public void Configure(EntityTypeBuilder<PortfolioProject> builder)
    {
        builder.HasKey(pp => pp.Id);

        builder.Property(pp => pp.Title)
            .IsRequired()
            .HasMaxLength(150);

        builder.Property(pp => pp.Description)
            .HasMaxLength(2000);

        builder.Property(pp => pp.CreatedAt)
            .IsRequired();

        builder.HasOne(pp => pp.ProviderProfile)
            .WithMany(p => p.PortfolioProjects)
            .HasForeignKey(pp => pp.ProviderProfileId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(pp => pp.Service)
            .WithMany()
            .HasForeignKey(pp => pp.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(pp => pp.City)
            .WithMany()
            .HasForeignKey(pp => pp.CityId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(pp => pp.ProviderProfileId);
        builder.HasIndex(pp => pp.ServiceId);
        builder.HasIndex(pp => pp.CityId);
    }
}