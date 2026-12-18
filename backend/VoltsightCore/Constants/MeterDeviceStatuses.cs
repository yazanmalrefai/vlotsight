namespace VoltSight.Core.Constants;

/// <summary>FR-09: whether the meter simulator sends readings for a meter.</summary>
public static class MeterDeviceStatuses
{
    /// <summary>No device key yet.</summary>
    public const string NotConnected = "NOT_CONNECTED";

    /// <summary>Key created; the simulator has not sent a reading yet.</summary>
    public const string Waiting = "WAITING";

    /// <summary>The newest reading from the simulator is at most <see cref="OnlineWindow"/> old.</summary>
    public const string Online = "ONLINE";

    /// <summary>Key created, but no reading from the simulator for longer than <see cref="OnlineWindow"/>.</summary>
    public const string Offline = "OFFLINE";

    /// <summary>The simulator sends every hour, so 3 hours allow two missed readings.</summary>
    public static readonly TimeSpan OnlineWindow = TimeSpan.FromHours(3);
}
