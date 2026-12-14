namespace VoltSight.Core.Entities;

public class Alert
{
    public long AlertId { get; set; }
    public long RuleId { get; set; }
    public string AlertType { get; set; } = null!;
    public decimal ObservedValue { get; set; }
    public decimal? ExpectedValue { get; set; }
    public DateTimeOffset TriggeredAt { get; set; }

    public AlertRule Rule { get; set; } = null!;
    public Notification? Notification { get; set; }
}
