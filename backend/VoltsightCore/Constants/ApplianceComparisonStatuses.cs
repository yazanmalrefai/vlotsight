namespace VoltSight.Core.Constants;

/// <summary>FR-23: how the power of the user's appliance compares with its reference model.</summary>
public static class ApplianceComparisonStatuses
{
    public const string BelowReference = "BELOW_REFERENCE";
    public const string NearReference = "NEAR_REFERENCE";
    public const string AboveReference = "ABOVE_REFERENCE";

    /// <summary>Within this many percent of the reference counts as "near".</summary>
    public const decimal NearPercent = 10m;
}
