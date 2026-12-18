namespace VoltSight.MeterSimulator.Models;

/// <summary>What happened to one request to POST /api/device/readings.</summary>
public abstract record SendResult
{
    /// <summary>200: the readings are saved (or were already saved: Skipped).</summary>
    public sealed record Saved(int Accepted, int Skipped, decimal LastKwh, DateTimeOffset LastReadingAt, int AlertsTriggered) : SendResult;

    /// <summary>401: the key is wrong, replaced or removed. Sending again cannot help.</summary>
    public sealed record InvalidKey : SendResult;

    /// <summary>400 or 409: a reading breaks a rule. ReadingIndex is its position in the request.</summary>
    public sealed record Refused(int Status, string? Code, string? Detail, int? ReadingIndex) : SendResult;

    /// <summary>429, a server error or no connection: try again later with the same readings.</summary>
    public sealed record TryLater(string Reason) : SendResult;
}
