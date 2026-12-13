namespace VoltSight.Core.Entities;

public class AlertRule
{
    public long RuleId { get; set; }
    public long MeterId { get; set; }
    public string RuleType { get; set; } = null!;
    public decimal ThresholdValue { get; set; }
    public bool IsActive { get; set; } = true;

    public Meter Meter { get; set; } = null!;
}
