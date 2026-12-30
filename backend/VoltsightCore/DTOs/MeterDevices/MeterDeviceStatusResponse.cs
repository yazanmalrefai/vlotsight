namespace VoltSight.Core.DTOs.MeterDevices;

/// <summary>FR-09: whether a meter gets readings. LastReadingAt is null while the status is WAITING.</summary>
public record MeterDeviceStatusResponse(string Status, DateTimeOffset? LastReadingAt);
