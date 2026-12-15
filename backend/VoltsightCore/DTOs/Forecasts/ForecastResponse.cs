namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>
/// FR-19 and UC-05: the expected bill at the end of the month. AsOf is the last complete day with readings.
/// Model is null when Method is DAILY_AVERAGE.
/// </summary>
public record ForecastResponse(
    DateOnly AsOf,
    DateOnly PeriodStart,
    DateOnly PeriodEnd,
    decimal MonthToDateKwh,
    ForecastPoint Predicted,
    ForecastPoint Low,
    ForecastPoint High,
    string Method,
    ForecastModelInfo? Model,
    string ConfidenceNote,
    long BillId,
    string Disclaimer);
