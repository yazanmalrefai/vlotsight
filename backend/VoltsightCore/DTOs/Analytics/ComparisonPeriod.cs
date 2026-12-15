namespace VoltSight.Core.DTOs.Analytics;

/// <summary>
/// One side of a comparison. CostJd is the bill for these kWh alone, month by month; null when no tariff is in force.
/// AverageDailyKwh counts only the days with data. IsComplete is true when the readings cover the whole period.
/// </summary>
public record ComparisonPeriod(
    string Label,
    DateOnly From,
    DateOnly To,
    decimal Kwh,
    decimal? CostJd,
    decimal AverageDailyKwh,
    bool IsComplete);
