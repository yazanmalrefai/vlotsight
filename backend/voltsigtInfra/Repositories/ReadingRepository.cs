using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class ReadingRepository(VoltSightDbContext db) : Repository<Reading>(db), IReadingRepository
{
    public async Task<IReadOnlyDictionary<long, Reading>> GetLatestByMetersAsync(IReadOnlyCollection<long> meterIds, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(r => meterIds.Contains(r.MeterId))
            .GroupBy(r => r.MeterId)
            .Select(g => g.OrderByDescending(r => r.ReadingAt).First())
            .ToDictionaryAsync(r => r.MeterId, ct);

    public async Task<IReadOnlyList<Reading>> ListByMeterAsync(long meterId, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(r => r.MeterId == meterId)
            .OrderBy(r => r.ReadingAt)
            .ToListAsync(ct);

    public async Task<(IReadOnlyList<Reading> Items, int TotalCount)> GetPageAsync(
        long meterId, DateTimeOffset? from, DateTimeOffset? before, int page, int pageSize, CancellationToken ct = default)
    {
        var query = Set.AsNoTracking().Where(r => r.MeterId == meterId);
        if (from is not null)
            query = query.Where(r => r.ReadingAt >= from);
        if (before is not null)
            query = query.Where(r => r.ReadingAt < before);

        var total = await query.CountAsync(ct);
        var items = await query
            .OrderByDescending(r => r.ReadingAt)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);
        return (items, total);
    }
}
