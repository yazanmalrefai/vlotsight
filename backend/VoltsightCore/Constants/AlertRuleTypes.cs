namespace VoltSight.Core.Constants;

/// <summary>FR-20 and FR-21: what a user can be warned about.</summary>
public static class AlertRuleTypes
{
    /// <summary>The threshold is a number of kWh per month.</summary>
    public const string KwhLimit = "KWH_LIMIT";

    /// <summary>The threshold is a monthly budget in JD.</summary>
    public const string BudgetJd = "BUDGET_JD";

    /// <summary>The threshold is how many kWh before the next tier the user wants the warning.</summary>
    public const string TierWarning = "TIER_WARNING";

    /// <summary>FR-21: more use than the high value of the forecast. It has no threshold (0).</summary>
    public const string AboveForecast = "ABOVE_FORECAST";
}
