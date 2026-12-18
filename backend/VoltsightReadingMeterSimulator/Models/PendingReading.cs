namespace VoltSight.MeterSimulator.Models;

/// <summary>A reading the meter has made but the server has not confirmed yet. The same object as in the request body.</summary>
public record PendingReading(decimal ReadingKwh, DateTimeOffset ReadingAt, bool IsReplacement = false);
