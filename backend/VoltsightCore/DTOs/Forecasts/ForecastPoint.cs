namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>One possible end of the month. TierNo is the highest tier it would reach.</summary>
public record ForecastPoint(decimal Kwh, decimal Jd, int TierNo);
