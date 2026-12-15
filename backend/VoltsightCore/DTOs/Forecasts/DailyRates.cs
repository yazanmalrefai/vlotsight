namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>The expected average kWh per day for the rest of the month. Always 0 ≤ Low ≤ Predicted ≤ High.</summary>
public record DailyRates(double Low, double Predicted, double High);
