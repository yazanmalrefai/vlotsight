namespace VoltSight.MeterSimulator.Models;

/// <summary>
/// The memory of one meter, kept in the state file between runs, like the memory of a real smart meter.
/// Readings stay in Pending until the server confirms them, so after a network error the same numbers are sent again.
/// </summary>
public class MeterState
{
    /// <summary>The number of the newest reading the meter has made (sent or not). Null before the first reading.</summary>
    public decimal? LastKwh { get; set; }

    /// <summary>The time of that reading.</summary>
    public DateTimeOffset? LastReadingAt { get; set; }

    /// <summary>Readings not confirmed by the server yet, oldest first.</summary>
    public List<PendingReading> Pending { get; set; } = [];
}
