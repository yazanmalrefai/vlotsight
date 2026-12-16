using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class AlertRepository(VoltSightDbContext db) : Repository<Alert>(db), IAlertRepository
{
    public async Task<IReadOnlyList<Alert>> ListSinceAsync(long meterId, DateTimeOffset since, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(a => a.Rule.MeterId == meterId && a.TriggeredAt >= since)
            .ToListAsync(ct);

    public async Task<(IReadOnlyList<Alert> Items, int TotalCount)> GetPageAsync(
        long userId, long? meterId, int page, int pageSize, CancellationToken ct = default)
    {
        var query = Set.AsNoTracking()
            .Where(a => a.Rule.Meter.UserId == userId && (meterId == null || a.Rule.MeterId == meterId));

        var total = await query.CountAsync(ct);
        var items = await query
            .Include(a => a.Rule).ThenInclude(r => r.Meter).ThenInclude(m => m.User)
            .Include(a => a.Notification)
            .OrderByDescending(a => a.TriggeredAt).ThenByDescending(a => a.AlertId)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        return (items, total);
    }
}
