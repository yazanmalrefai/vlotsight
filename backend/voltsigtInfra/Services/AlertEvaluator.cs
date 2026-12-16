using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Entities;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-20 and FR-21: the conditions of the alert rules.</summary>
public class AlertEvaluator : IAlertEvaluator
{
    public IReadOnlyList<AlertFinding> Evaluate(IEnumerable<AlertRule> rules, MonthStatus month) =>
        rules.Where(r => r.IsActive).Select(r => Evaluate(r, month)).OfType<AlertFinding>().ToList();

    private static AlertFinding? Evaluate(AlertRule rule, MonthStatus month)
    {
        var limit = rule.ThresholdValue;
        return rule.RuleType switch
        {
            AlertRuleTypes.KwhLimit when month.Kwh > limit =>
                new AlertFinding(rule, AlertTypes.KwhLimit, month.Kwh, limit),

            AlertRuleTypes.BudgetJd when month.Bill?.TotalJd > limit =>
                new AlertFinding(rule, AlertTypes.BudgetJd, month.Bill.TotalJd, limit),

            AlertRuleTypes.BudgetJd when month.ForecastJd > limit =>
                new AlertFinding(rule, AlertTypes.BudgetForecast, month.ForecastJd.Value, limit),

            AlertRuleTypes.TierWarning when month.Bill?.NextTier is { } next && next.RemainingKwh <= limit =>
                new AlertFinding(rule, AlertTypes.TierWarning, month.Kwh, next.StartsAfterKwh),

            AlertRuleTypes.AboveForecast when month.CompleteKwh > month.ExpectedHighKwh =>
                new AlertFinding(rule, AlertTypes.AboveForecast, month.CompleteKwh, month.ExpectedHighKwh.Value),

            _ => null,
        };
    }
}
