using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Constants;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class TariffVersionRepository(VoltSightDbContext db) : Repository<TariffVersion>(db), ITariffVersionRepository
{
    private IQueryable<TariffVersion> WithDetails => Set
        .Include(v => v.Tiers)
        .Include(v => v.Deductions)
        .Include(v => v.OtherCharges)
        .AsSplitQuery();

    private IQueryable<TariffVersion> Published => WithDetails.AsNoTracking().Where(v => v.Status != TariffStatuses.Draft);

    public Task<TariffVersion?> GetInForceAsync(DateOnly day, CancellationToken ct = default) =>
        Published
            .OrderBy(v => v.VersionId)
            .FirstOrDefaultAsync(v => v.EffectiveFrom <= day && (v.EffectiveTo == null || v.EffectiveTo > day), ct);

    public Task<TariffVersion?> GetWithDetailsAsync(long versionId, CancellationToken ct = default) =>
        WithDetails.OrderBy(v => v.VersionId).FirstOrDefaultAsync(v => v.VersionId == versionId, ct);

    public async Task<IReadOnlyList<TariffVersion>> ListPublishedAsync(CancellationToken ct = default) =>
        await Published.ToListAsync(ct);

    public async Task<IReadOnlyList<TariffVersion>> ListNewestFirstAsync(CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .OrderByDescending(v => v.EffectiveFrom).ThenByDescending(v => v.VersionId)
            .ToListAsync(ct);

    public Task LockForChangeAsync(CancellationToken ct = default) =>
        Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.tariff_version FOR UPDATE", ct);

    public Task LockForBillsAsync(CancellationToken ct = default) =>
        Db.Database.ExecuteSqlAsync($"SELECT 1 FROM public.tariff_version FOR SHARE", ct);
}
