using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-22: which phones receive push notifications.</summary>
public class DeviceTokenService(IDeviceTokenRepository repository, IJordanCalendar calendar, IUnitOfWork unitOfWork)
    : BaseService<DeviceToken>(repository, unitOfWork), IDeviceTokenService
{
    /// <summary>More phones than anyone uses: older tokens are removed.</summary>
    private const int MaxDevices = 10;

    protected new IDeviceTokenRepository Repository { get; } = repository;

    public async Task RegisterAsync(long userId, RegisterDeviceRequest request, CancellationToken ct = default)
    {
        await Repository.SaveAsync(new DeviceToken
        {
            UserId = userId,
            FcmToken = request.FcmToken,
            Platform = request.Platform,
            UpdatedAt = calendar.Now,
        }, ct);

        var tooMany = (await Repository.ListByUserAsync(userId, ct)).Skip(MaxDevices).Select(d => d.FcmToken).ToList();
        if (tooMany.Count > 0)
            await Repository.DeleteAsync(userId, tooMany, ct);
    }

    public Task UnregisterAsync(long userId, string fcmToken, CancellationToken ct = default) =>
        Repository.DeleteAsync(userId, [fcmToken], ct);
}
