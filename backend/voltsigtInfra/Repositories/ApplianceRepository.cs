using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class ApplianceRepository(VoltSightDbContext db) : Repository<Appliance>(db), IApplianceRepository
{
    public async Task<IReadOnlyList<Appliance>> ListByMeterAsync(long meterId, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Include(a => a.Reference)
            .Where(a => a.MeterId == meterId)
            .OrderBy(a => a.ApplianceId)
            .ToListAsync(ct);

    public Task<Appliance?> GetByUserAsync(long userId, long applianceId, CancellationToken ct = default) =>
        Set.Include(a => a.Reference)
            .FirstOrDefaultAsync(a => a.ApplianceId == applianceId && a.Meter.UserId == userId, ct);
}
