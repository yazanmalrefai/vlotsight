using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>FR-19: chooses the method (model or daily average) and forecasts a month from a meter's readings.</summary>
public interface IMeterForecaster
{
    /// <summary>The days before the month that a forecast needs: load the consumption from this day on.</summary>
    DateOnly FirstDayNeeded(DateOnly month);

    /// <param name="month">The first day of the month.</param>
    /// <param name="orderedReadings">Oldest first. Leave out the newest ones to get the forecast of an earlier day.</param>
    /// <param name="days">The daily consumption from FirstDayNeeded until the end of the month.</param>
    Task<MeterForecast> ForecastAsync(
        DateOnly month, IReadOnlyList<Reading> orderedReadings, IReadOnlyList<DailyConsumption> days, CancellationToken ct = default);
}
