using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-09: whether the meter simulator sends readings for the user's meters.</summary>
public class MeterDeviceService(IMeterService meters) : IMeterDeviceService
{
    public async Task<MeterDeviceStatusResponse> GetStatusAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var meter = await meters.GetAsync(userId, meterId, ct);
        return new MeterDeviceStatusResponse(meter.DeviceStatus, meter.LastReading?.ReadingAt);
    }
}
