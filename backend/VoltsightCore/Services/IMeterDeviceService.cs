using VoltSight.Core.DTOs.MeterDevices;

namespace VoltSight.Core.Services;

/// <summary>FR-09: whether the meter simulator sends readings for the user's meters.</summary>
public interface IMeterDeviceService
{
    Task<MeterDeviceStatusResponse> GetStatusAsync(long userId, long meterId, CancellationToken ct = default);
}
