namespace VoltSight.MeterSimulator.Models;

/// <summary>What happened to a reading that was sent.</summary>
public abstract record SendResult
{
    /// <summary>The reading is saved (or was already saved).</summary>
    public sealed record Saved(int AlertsTriggered) : SendResult;

    /// <summary>Not saved. The next round continues from the server's last reading, so no use is lost.</summary>
    public sealed record Failed(string Reason) : SendResult;
}
