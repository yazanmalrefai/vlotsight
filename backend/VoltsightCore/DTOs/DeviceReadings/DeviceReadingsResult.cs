namespace VoltSight.Core.DTOs.DeviceReadings;

/// <summary>
/// FR-09: the answer to the meter simulator. Skipped readings were already saved with the same time and kWh,
/// so sending a request again is safe. AlertsTriggered is the number of alerts these readings caused.
/// </summary>
public record DeviceReadingsResult(long MeterId, int Accepted, int Skipped, DeviceLastReading LastReading, int AlertsTriggered);
