namespace VoltSight.Core.Entities;

public class DailyConsumption
{
    public long MeterId { get; set; }
    public DateOnly Day { get; set; }
    public decimal Kwh { get; set; }
    public bool IsInterpolated { get; set; }

    public Meter Meter { get; set; } = null!;
}
