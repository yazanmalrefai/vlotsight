using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts rules, alerts and notifications to response DTOs.</summary>
public static class AlertMappings
{
    public static AlertRuleResponse ToResponse(this AlertRule r) =>
        new(r.RuleId, r.MeterId, r.RuleType, r.ThresholdValue, r.IsActive);
}
