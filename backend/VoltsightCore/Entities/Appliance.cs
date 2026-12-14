namespace VoltSight.Core.Entities;

public class Appliance
{
    public long ApplianceId { get; set; }
    public long MeterId { get; set; }
    public long? RefId { get; set; }
    public string ApplianceType { get; set; } = null!;
    public decimal RatedPowerW { get; set; }
    public decimal HoursPerDay { get; set; }

    public Meter Meter { get; set; } = null!;
    public ApplianceReference? Reference { get; set; }
}
