namespace Herafy.Domain.Entities.Catalog;

public class Location
{
    public int Id { get; set; }
    public string NameAr { get; set; } = string.Empty;
    public int? ParentId { get; set; }
    public bool IsActive { get; set; } = true;

    public Location? Parent { get; set; }
    public ICollection<Location> Children { get; set; } = [];
}