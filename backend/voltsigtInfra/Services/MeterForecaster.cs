using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-19: used by the forecast screen and by the alerts, so both always say the same.</summary>
public class MeterForecaster(
    IModelVersionRepository models,
    IForecastModelStore modelStore,
    IMonthForecaster forecaster,
    IConsumptionCalculator calculator,
    IJordanCalendar calendar) : IMeterForecaster
{
    /// <summary>UC-05: fewer complete days say too little about the month.</summary>
    public const int MinDays = 3;

    /// <summary>The model needs this many days in a row.</summary>
    private const int ModelDays = 30;

    public DateOnly FirstDayNeeded(DateOnly month) => month.AddDays(-ModelDays);

    public async Task<MeterForecast> ForecastAsync(
        DateOnly month, IReadOnlyList<Reading> orderedReadings, IReadOnlyList<DailyConsumption> days, CancellationToken ct = default)
    {
        // The day of the last reading is usually not finished, so the forecast starts from the day before it.
        var asOf = orderedReadings.Count == 0
            ? month.AddDays(-1)
            : calendar.DayOf(orderedReadings[^1].ReadingAt).AddDays(-1);

        var complete = days
            .Where(d => d.Day >= month && d.Day <= asOf && IsCovered(orderedReadings, d.Day, d.Day))
            .Select(d => d.Kwh)
            .ToList();
        if (complete.Count < MinDays)
            return new MeterForecast(asOf, complete.Count, complete.Sum(), null, null);

        var first = asOf.AddDays(1 - ModelDays);
        var (version, model) = IsCovered(orderedReadings, first, asOf) ? await FindActiveModelAsync(ct) : default;
        var forecast = model is null
            ? forecaster.FromAverage(month, complete)
            : forecaster.FromModel(model, asOf, days.Where(d => d.Day >= first && d.Day <= asOf).Select(d => d.Kwh).ToList());

        return new MeterForecast(asOf, complete.Count, complete.Sum(), forecast, version);
    }

    /// <summary>Both are null when no model is active or its files cannot be used: then the daily average is used.</summary>
    private async Task<(ModelVersion? Version, IForecastModel? Model)> FindActiveModelAsync(CancellationToken ct)
    {
        var version = await models.FirstOrDefaultAsync(m => m.IsActive, ct);
        var model = version is null ? null : modelStore.Find(version.Name);
        return model is null ? default : (version, model);
    }

    private bool IsCovered(IReadOnlyList<Reading> orderedReadings, DateOnly from, DateOnly to) =>
        calculator.IsFullyCovered(orderedReadings, calendar.StartOf(from), calendar.StartOf(to.AddDays(1)));
}
