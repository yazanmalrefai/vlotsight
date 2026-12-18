namespace VoltSight.Core.DTOs.DeviceReadings;

/// <summary>The meter's newest reading, so a restarted simulator can continue from it.</summary>
public record DeviceLastReading(decimal ReadingKwh, DateTimeOffset ReadingAt);
