using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>Sends readings to the VoltSight API.</summary>
public interface IReadingSender
{
    /// <summary>POST /api/device/readings with the meter's key. Never throws for a network or HTTP error.</summary>
    Task<SendResult> SendAsync(string deviceKey, IReadOnlyList<PendingReading> readings, CancellationToken ct = default);
}
