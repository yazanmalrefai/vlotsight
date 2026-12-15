namespace VoltSight.Core.DTOs.Analytics;

/// <summary>FR-17: a chart. Points has one entry for every day, month or year from From to To, without gaps.</summary>
public record ChartResponse(
    string Granularity,
    DateOnly From,
    DateOnly To,
    string Unit,
    IReadOnlyList<ChartPoint> Points,
    decimal TotalKwh,
    decimal? AverageKwh);
