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
}
