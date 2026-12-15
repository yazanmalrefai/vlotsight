namespace VoltSight.Core.DTOs.Analytics;

/// <summary>
/// Kwh is null when nothing is known about the period. CostJd is null for days, because the tiers apply to a whole month.
/// IsPartial is true when the readings cover only a part of the period.
/// </summary>
public record ChartPoint(string Label, DateOnly PeriodStart, decimal? Kwh, decimal? CostJd, bool IsPartial);
