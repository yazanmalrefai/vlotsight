using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class AlertRuleRepository(VoltSightDbContext db) : Repository<AlertRule>(db), IAlertRuleRepository
{
    public async Task<IReadOnlyList<AlertRule>> ListByMeterAsync(long meterId, CancellationToken ct = default) =>
        await Set.AsNoTracking()
            .Where(r => r.MeterId == meterId)
            .OrderBy(r => r.RuleId)
            .ToListAsync(ct);

    public Task<AlertRule?> GetByUserAsync(long userId, long ruleId, CancellationToken ct = default) =>
        Set.FirstOrDefaultAsync(r => r.RuleId == ruleId && r.Meter.UserId == userId, ct);
}
