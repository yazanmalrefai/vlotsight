using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Alerts;

/// <summary>FR-20 and FR-21: add a rule to a meter.</summary>
public class CreateAlertRuleRequest : AlertRuleRequest
{
    [Required, AllowedValues(AlertRuleTypes.KwhLimit, AlertRuleTypes.BudgetJd, AlertRuleTypes.TierWarning, AlertRuleTypes.AboveForecast,
        ErrorMessage = "RuleType must be KWH_LIMIT, BUDGET_JD, TIER_WARNING or ABOVE_FORECAST.")]
    public string RuleType { get; set; } = null!;
}
