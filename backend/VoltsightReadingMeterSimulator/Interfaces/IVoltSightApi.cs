using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>The VoltSight API. Never throws for a network or HTTP error.</summary>
public interface IVoltSightApi
{
    /// <summary>GET /api/device/meters: all registered meters, or null when the server cannot be reached.</summary>
    Task<IReadOnlyList<RegisteredMeter>?> ListMetersAsync(CancellationToken ct = default);

    /// <summary>POST /api/device/meters/{meterId}/readings.</summary>
    Task<SendResult> SendAsync(long meterId, NewReading reading, CancellationToken ct = default);
}
