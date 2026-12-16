namespace VoltSight.Core.Constants;

/// <summary>What an alert says. The same names as the rules, but a budget rule can give two different alerts.</summary>
public static class AlertTypes
{
    public const string KwhLimit = AlertRuleTypes.KwhLimit;

    /// <summary>The bill until today is above the budget.</summary>
    public const string BudgetJd = AlertRuleTypes.BudgetJd;

    /// <summary>The bill is still below the budget, but the forecast of the whole month is above it.</summary>
    public const string BudgetForecast = "BUDGET_FORECAST";

    public const string TierWarning = AlertRuleTypes.TierWarning;
    public const string AboveForecast = AlertRuleTypes.AboveForecast;
}
