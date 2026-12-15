using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="DeviceToken"/>. Save and Delete write directly, without SaveChangesAsync.</summary>
public interface IDeviceTokenRepository : IRepository<DeviceToken>
{
    /// <summary>Adds the phone. A phone that is already known moves to this user.</summary>
    Task SaveAsync(DeviceToken device, CancellationToken ct = default);

    /// <summary>The user's phones, the most recently registered first.</summary>
    Task<IReadOnlyList<DeviceToken>> ListByUserAsync(long userId, CancellationToken ct = default);

    /// <summary>Removes phones of this user. Unknown tokens are ignored.</summary>
    Task DeleteAsync(long userId, IReadOnlyCollection<string> fcmTokens, CancellationToken ct = default);
}
