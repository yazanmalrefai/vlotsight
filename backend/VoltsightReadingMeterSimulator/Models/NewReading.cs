namespace VoltSight.MeterSimulator.Models;

/// <summary>A reading to send. The same object as in the request body.</summary>
public record NewReading(decimal ReadingKwh, DateTimeOffset ReadingAt, bool IsReplacement = false);
