using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-22: the phones that receive push notifications.</summary>
public interface IDeviceTokenService : IBaseService<DeviceToken>
{
    /// <summary>Call it after login and when Firebase gives a new token.</summary>
    Task RegisterAsync(long userId, RegisterDeviceRequest request, CancellationToken ct = default);

    /// <summary>Call it before logout. An unknown token is not an error.</summary>
    Task UnregisterAsync(long userId, string fcmToken, CancellationToken ct = default);
}
