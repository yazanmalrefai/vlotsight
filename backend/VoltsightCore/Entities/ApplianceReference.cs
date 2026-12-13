namespace VoltSight.Core.Entities;

public class ApplianceReference
{
    public long RefId { get; set; }
    public string ApplianceType { get; set; } = null!;
    public string? Brand { get; set; }
    public string? Model { get; set; }
    public decimal RatedPowerW { get; set; }
}
