using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="AlertRule"/>.</summary>
public interface IAlertRuleRepository : IRepository<AlertRule>
{
    /// <summary>The rules of a meter, oldest first.</summary>
    Task<IReadOnlyList<AlertRule>> ListByMeterAsync(long meterId, CancellationToken ct = default);

    /// <summary>The rule, tracked, or null if it does not exist or its meter belongs to someone else.</summary>
    Task<AlertRule?> GetByUserAsync(long userId, long ruleId, CancellationToken ct = default);
}
