namespace VoltSight.Core.DTOs.MeterDevices;

/// <summary>
/// FR-09: the meter simulator connection of a meter. KeyCreatedAt, KeyHint (last 4 characters of the key)
/// and LastReadingAt are null when the status is NOT_CONNECTED.
/// </summary>
public record MeterDeviceStatusResponse(string Status, DateTimeOffset? KeyCreatedAt, string? KeyHint, DateTimeOffset? LastReadingAt);
