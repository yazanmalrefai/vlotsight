namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>What the model knows at the end of a day. RecentMean30 needs 30 known days in a row.</summary>
public record ForecastFeatures(
    int Day,
    int DaysLeft,
    int Month,
    int DaysInMonth,
    double MonthToDate,
    double AverageSoFar,
    double RecentMean7,
    double RecentMean30);
