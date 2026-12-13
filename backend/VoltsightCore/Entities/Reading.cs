namespace VoltSight.Core.Entities;

/// <summary>A cumulative meter reading (not a consumption difference).</summary>
public class Reading
{
    public long ReadingId { get; set; }
    public long MeterId { get; set; }
    public decimal ReadingKwh { get; set; }
    public DateTimeOffset ReadingAt { get; set; }
    public string Source { get; set; } = Constants.ReadingSources.Manual;
    public bool IsReplacement { get; set; }

    public Meter Meter { get; set; } = null!;
}
