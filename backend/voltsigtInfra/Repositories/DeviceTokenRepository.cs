using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class DeviceTokenRepository(VoltSightDbContext db) : Repository<DeviceToken>(db), IDeviceTokenRepository
{
    // One statement, so two requests with the same new token at the same moment both succeed.
    public Task SaveAsync(DeviceToken device, CancellationToken ct = default) =>
        Db.Database.ExecuteSqlAsync($"""
            INSERT INTO public.device_token (user_id, fcm_token, platform, updated_at)
            VALUES ({device.UserId}, {device.FcmToken}, {device.Platform}, {device.UpdatedAt})
            ON CONFLICT (fcm_token) DO UPDATE
            SET user_id = excluded.user_id, platform = excluded.platform, updated_at = excluded.updated_at
            """, ct);

    public async Task<IReadOnlyList<DeviceToken>> ListByUserAsync(long userId, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(d => d.UserId == userId)
            .OrderByDescending(d => d.UpdatedAt).ThenByDescending(d => d.DeviceId)
            .ToListAsync(ct);

    public Task DeleteAsync(long userId, IReadOnlyCollection<string> fcmTokens, CancellationToken ct = default) =>
        Set.Where(d => d.UserId == userId && fcmTokens.Contains(d.FcmToken)).ExecuteDeleteAsync(ct);
}
