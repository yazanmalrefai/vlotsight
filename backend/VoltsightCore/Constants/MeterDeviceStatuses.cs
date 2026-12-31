namespace VoltSight.Core.Constants;

/// <summary>FR-09: whether the meter simulator sends readings for a meter. Every registered meter is connected by itself.</summary>
public static class MeterDeviceStatuses
{
    /// <summary>The meter has no reading yet.</summary>
    public const string Waiting = "WAITING";

    /// <summary>The newest reading is at most <see cref="OnlineWindow"/> old.</summary>
    public const string Online = "ONLINE";

    /// <summary>No reading for longer than <see cref="OnlineWindow"/>.</summary>
    public const string Offline = "OFFLINE";

    /// <summary>The simulator sends every 30 seconds, so 2 minutes allow three missed readings.</summary>
    public static readonly TimeSpan OnlineWindow = TimeSpan.FromMinutes(2);
}
