using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Constants;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class MeterRepository(VoltSightDbContext db) : Repository<Meter>(db), IMeterRepository
{
    public async Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Include(m => m.HouseholdProfile)
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.MeterId)
            .ToListAsync(ct);

    public Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default) =>
        Set.AnyAsync(m => m.UserId == userId && m.CategoryCode == SubscriberCategories.Subsidized, ct);
}
