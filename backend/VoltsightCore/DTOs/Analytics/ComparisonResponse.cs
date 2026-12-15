namespace VoltSight.Core.DTOs.Analytics;

/// <summary>
/// FR-18: A minus B. DifferencePercent is relative to B, and null when B is 0 kWh.
/// Trend is UP, DOWN or SAME (within 2%).
/// </summary>
public record ComparisonResponse(
    ComparisonPeriod PeriodA,
    ComparisonPeriod PeriodB,
    decimal DifferenceKwh,
    decimal? DifferencePercent,
    string Trend);
