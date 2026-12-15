namespace VoltSight.Core.Constants;

/// <summary>FR-19: how a forecast was made.</summary>
public static class ForecastMethods
{
    public const string Model = "MODEL";

    /// <summary>UC-05: used when the history is too short for the model, or no model is active.</summary>
    public const string DailyAverage = "DAILY_AVERAGE";
}
