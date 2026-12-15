namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>The expected kWh of a whole month. Always LowKwh ≤ PredictedKwh ≤ HighKwh.</summary>
public record MonthForecast(decimal LowKwh, decimal PredictedKwh, decimal HighKwh);
