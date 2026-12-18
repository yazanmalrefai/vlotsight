using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class ApplianceReferenceRepository(VoltSightDbContext db) : Repository<ApplianceReference>(db), IApplianceReferenceRepository
{
    public async Task<IReadOnlyList<ApplianceReference>> ListByTypeAsync(string? applianceType, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(r => applianceType == null || r.ApplianceType == applianceType)
            .OrderBy(r => r.ApplianceType).ThenBy(r => r.Brand).ThenBy(r => r.Model).ThenBy(r => r.RatedPowerW)
            .ToListAsync(ct);

    public Task<bool> ExistsAsync(string applianceType, string? brand, string? model, long? exceptRefId, CancellationToken ct = default)
    {
        var brandLower = (brand ?? "").ToLower();
        var modelLower = (model ?? "").ToLower();
        return Set.AnyAsync(r =>
            r.ApplianceType == applianceType
            && (r.Brand ?? "").ToLower() == brandLower
            && (r.Model ?? "").ToLower() == modelLower
            && r.RefId != exceptRefId, ct);
    }
}
