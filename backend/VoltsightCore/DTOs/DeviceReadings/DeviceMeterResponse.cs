namespace VoltSight.Core.DTOs.DeviceReadings;

/// <summary>FR-09: a registered meter for the meter simulator. LastReading is null for a new meter.</summary>
public record DeviceMeterResponse(long MeterId, DeviceLastReading? LastReading);
