using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-09: connecting the user's meters to the meter simulator with a secret device key.</summary>
public interface IMeterDeviceService : IBaseService<MeterDevice>
{
    Task<MeterDeviceStatusResponse> GetStatusAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>Creates a new key, or replaces the old one, which stops working at once.</summary>
    Task<DeviceKeyResponse> CreateKeyAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>Removes the key. The readings already saved stay.</summary>
    Task DisconnectAsync(long userId, long meterId, CancellationToken ct = default);
}
