using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Constants;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class MeterRepository(VoltSightDbContext db) : Repository<Meter>(db), IMeterRepository
{
    private IQueryable<Meter> WithDetails => Set
        .Include(m => m.Company)
        .Include(m => m.Governorate)
        .Include(m => m.HouseholdProfile)
        .Include(m => m.Device);

    public async Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default) =>
        await WithDetails.AsNoTracking()
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.MeterId)
            .ToListAsync(ct);

    public Task<Meter?> GetByUserAsync(long userId, long meterId, CancellationToken ct = default) =>
        WithDetails.FirstOrDefaultAsync(m => m.MeterId == meterId && m.UserId == userId, ct);

    public Task LockAsync(long meterId, CancellationToken ct = default) =>
        Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.meter WHERE meter_id = {meterId} FOR NO KEY UPDATE", ct);

    public Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default) =>
        Set.AnyAsync(m => m.UserId == userId && m.CategoryCode == SubscriberCategories.Subsidized, ct);

    public Task<bool> NumberExistsAsync(long companyId, string meterNumber, long? exceptMeterId = null, CancellationToken ct = default) =>
        Set.AnyAsync(m => m.CompanyId == companyId && m.MeterNumber == meterNumber
                          && (exceptMeterId == null || m.MeterId != exceptMeterId), ct);
}
