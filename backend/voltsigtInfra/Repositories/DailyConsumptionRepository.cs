using Microsoft.EntityFrameworkCore;
using VoltSight.Core.DTOs.Consumption;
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

    public async Task<IReadOnlyList<MonthlyUsage>> ListMonthlyUsageAsync(long? meterId, DateOnly? from, CancellationToken ct = default)
    {
        var months = await Set
            .Where(d => (meterId == null || d.MeterId == meterId) && (from == null || d.Day >= from))
            .Join(Db.Set<Meter>(), d => d.MeterId, m => m.MeterId, (d, m) => new { d.MeterId, m.CategoryCode, d.Day, d.Kwh })
            .GroupBy(x => new { x.MeterId, x.CategoryCode, x.Day.Year, x.Day.Month })
            .Select(g => new { g.Key, Kwh = g.Sum(x => x.Kwh) })
            .ToListAsync(ct);

        return months
            .Select(x => new MonthlyUsage(x.Key.MeterId, x.Key.CategoryCode, new DateOnly(x.Key.Year, x.Key.Month, 1), x.Kwh))
            .ToList();
    }
}
