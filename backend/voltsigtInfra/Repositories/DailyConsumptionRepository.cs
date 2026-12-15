using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class DailyConsumptionRepository(VoltSightDbContext db) : Repository<DailyConsumption>(db), IDailyConsumptionRepository
{
    public async Task<IReadOnlyList<DailyConsumption>> ListPeriodAsync(long meterId, DateOnly from, DateOnly to, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(d => d.MeterId == meterId && d.Day >= from && d.Day <= to)
            .OrderBy(d => d.Day)
            .ToListAsync(ct);

    public async Task<IReadOnlyList<DailyConsumption>> ListForUpdateAsync(long meterId, CancellationToken ct = default) =>
        await Set.Where(d => d.MeterId == meterId).ToListAsync(ct);
}
