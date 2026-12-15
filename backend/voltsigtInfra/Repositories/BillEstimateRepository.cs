using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class BillEstimateRepository(VoltSightDbContext db) : Repository<BillEstimate>(db), IBillEstimateRepository
{
    private IQueryable<BillEstimate> Actual => Set.Where(b => !b.IsProjection);

    public Task<BillEstimate?> GetByUserAsync(long userId, long billId, CancellationToken ct = default) =>
        Set.AsNoTracking()
            .Include(b => b.Meter)
            .FirstOrDefaultAsync(b => b.BillId == billId && b.Meter.UserId == userId, ct);

    public Task<BillEstimate?> GetActualAsync(long meterId, DateOnly month, CancellationToken ct = default) =>
        Actual.AsNoTracking().FirstOrDefaultAsync(b => b.MeterId == meterId && b.PeriodStart == month, ct);

    public async Task<IReadOnlyList<BillEstimate>> ListActualAsync(long meterId, int year, CancellationToken ct = default) =>
        await Actual.AsNoTracking()
            .Where(b => b.MeterId == meterId && b.PeriodStart.Year == year)
            .OrderByDescending(b => b.PeriodStart)
            .ToListAsync(ct);

    public async Task<IReadOnlyList<BillEstimate>> ListActualForUpdateAsync(long? meterId, DateOnly? from, CancellationToken ct = default) =>
        await Actual
            .Include(b => b.Lines)
            .Where(b => (meterId == null || b.MeterId == meterId) && (from == null || b.PeriodStart >= from))
            .ToListAsync(ct);

    public Task<BillEstimate?> GetProjectionForUpdateAsync(long meterId, DateOnly month, CancellationToken ct = default) =>
        Set.Include(b => b.Lines)
            .FirstOrDefaultAsync(b => b.IsProjection && b.MeterId == meterId && b.PeriodStart == month, ct);
}
