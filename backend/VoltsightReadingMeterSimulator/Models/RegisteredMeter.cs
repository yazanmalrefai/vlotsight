namespace VoltSight.MeterSimulator.Models;

/// <summary>A meter registered in VoltSight, with its newest saved reading (null for a new meter).</summary>
public record RegisteredMeter(long MeterId, SavedReading? LastReading);

/// <summary>A reading that the server has saved.</summary>
public record SavedReading(decimal ReadingKwh, DateTimeOffset ReadingAt);
