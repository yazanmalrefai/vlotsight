namespace VoltSight.Core.DTOs.MeterDevices;

/// <summary>FR-09: a new device key. It is shown only in this answer; the server keeps only its hash.</summary>
public record DeviceKeyResponse(long MeterId, string DeviceKey, DateTimeOffset KeyCreatedAt);
