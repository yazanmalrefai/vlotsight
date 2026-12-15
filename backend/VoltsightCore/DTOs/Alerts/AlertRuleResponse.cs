namespace VoltSight.Core.DTOs.Alerts;

public record AlertRuleResponse(long RuleId, long MeterId, string RuleType, decimal ThresholdValue, bool IsActive);
