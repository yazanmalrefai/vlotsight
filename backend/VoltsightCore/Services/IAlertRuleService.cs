using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-20 and FR-21: the alert rules of the user's meters. A meter has at most one rule of each type.</summary>
public interface IAlertRuleService : IBaseService<AlertRule>
{
    Task<IReadOnlyList<AlertRuleResponse>> ListAsync(long userId, long meterId, CancellationToken ct = default);

    Task<AlertRuleResponse> AddAsync(long userId, long meterId, CreateAlertRuleRequest request, CancellationToken ct = default);

    Task<AlertRuleResponse> ChangeAsync(long userId, long ruleId, AlertRuleRequest request, CancellationToken ct = default);

    /// <summary>Deletes the rule with its alerts and notifications.</summary>
    Task RemoveAsync(long userId, long ruleId, CancellationToken ct = default);
}
