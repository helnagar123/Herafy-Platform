namespace Herafy.Infrastructure.Persistence.Configurations;

public class ServiceConfiguration : IEntityTypeConfiguration<Service>
{
    public void Configure(EntityTypeBuilder<Service> builder)
    {
        builder.HasKey(s => s.Id);

        builder.Property(s => s.NameAr)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(s => s.Description)
            .HasMaxLength(1000);

        builder.Property(s => s.ApprovalStatus)
            .IsRequired();

        builder.Property(s => s.IsActive)
            .HasDefaultValue(true);

        builder.HasOne(s => s.Parent)
            .WithMany(s => s.SubServices)
            .HasForeignKey(s => s.ParentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(s => s.SuggestedByProvider)
            .WithMany()
            .HasForeignKey(s => s.SuggestedByProviderId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasIndex(s => s.ParentId);
        builder.HasIndex(s => new { s.ApprovalStatus, s.IsActive });
    }
}