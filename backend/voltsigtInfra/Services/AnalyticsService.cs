using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Analytics;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Core.Validation;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-17: charts. FR-18 is in AnalyticsService.Comparison.cs.</summary>
public partial class AnalyticsService(
    IDailyConsumptionRepository consumption,
    IReadingRepository readings,
    IMeterService meters,
    IConsumptionCalculator calculator,
    IUsagePricer pricer,
    IJordanCalendar calendar) : IAnalyticsService
{
    private const int MaxDays = 366;
    private const int MaxMonths = 120;

    public async Task<ChartResponse> GetChartAsync(long userId, long meterId, ChartQuery query, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        query.EnsureValid();

        return query.Granularity switch
        {
            ChartGranularities.Yearly => await GetYearlyAsync(meter, query, ct),
            ChartGranularities.Monthly => await GetMonthlyAsync(meter, query, ct),
            _ => await GetDailyAsync(meter, query, ct),
        };
    }

    /// <summary>Default: the last 30 days.</summary>
    private async Task<ChartResponse> GetDailyAsync(Meter meter, ChartQuery query, CancellationToken ct)
    {
        var to = query.To ?? calendar.Today;
        var from = query.From ?? to.AddDays(-29);
        EnsureRange(from, to, to.DayNumber - from.DayNumber + 1, MaxDays, "days");

        var kwhByDay = (await consumption.ListPeriodAsync(meter.MeterId, from, to, ct)).ToDictionary(d => d.Day, d => d.Kwh);
        var allReadings = await readings.ListByMeterAsync(meter.MeterId, ct);

        var points = new List<ChartPoint>();
        for (var day = from; day <= to; day = day.AddDays(1))
        {
            decimal? kwh = kwhByDay.TryGetValue(day, out var value) ? value : null;
            points.Add(new ChartPoint(Format(day, "yyyy-MM-dd"), day, kwh, null, kwh is not null && !IsCovered(allReadings, day, day)));
        }
        return ToChart(query.Granularity, from, to, points);
    }

    /// <summary>Whole months. Default: the last 12 months with the current one.</summary>
    private async Task<ChartResponse> GetMonthlyAsync(Meter meter, ChartQuery query, CancellationToken ct)
    {
        var to = (query.To ?? calendar.Today).EndOfMonth();
        var from = query.From?.StartOfMonth() ?? to.StartOfMonth().AddMonths(-11);
        EnsureRange(from, to, (to.Year - from.Year) * 12 + to.Month - from.Month + 1, MaxMonths, "months");

        var (kwhByMonth, costByMonth) = await LoadMonthsAsync(meter, ct);
        var allReadings = await readings.ListByMeterAsync(meter.MeterId, ct);

        var points = new List<ChartPoint>();
        for (var month = from; month <= to; month = month.AddMonths(1))
        {
            decimal? kwh = kwhByMonth.TryGetValue(month, out var value) ? value : null;
            points.Add(new ChartPoint(
                Format(month, "yyyy-MM"), month, kwh, costByMonth.GetValueOrDefault(month),
                kwh is not null && !IsCovered(allReadings, month, month.EndOfMonth())));
        }
        return ToChart(query.Granularity, from, to, points);
    }

    /// <summary>Whole years. Default: from the first year with data until the current year.</summary>
    private async Task<ChartResponse> GetYearlyAsync(Meter meter, ChartQuery query, CancellationToken ct)
    {
        var (kwhByMonth, costByMonth) = await LoadMonthsAsync(meter, ct);
        var allReadings = await readings.ListByMeterAsync(meter.MeterId, ct);

        var lastYear = (query.To ?? calendar.Today).Year;
        var firstYear = query.From?.Year ?? kwhByMonth.Keys.Select(m => m.Year).Append(lastYear).Min();
        EnsureRange(new DateOnly(firstYear, 1, 1), new DateOnly(lastYear, 12, 31));

        var points = new List<ChartPoint>();
        for (var year = firstYear; year <= lastYear; year++)
        {
            var start = new DateOnly(year, 1, 1);
            var months = kwhByMonth.Keys.Where(m => m.Year == year).ToList();
            points.Add(months.Count == 0
                ? new ChartPoint($"{year}", start, null, null, false)
                : new ChartPoint(
                    $"{year}", start, months.Sum(m => kwhByMonth[m]), Total(months.Select(m => costByMonth[m])),
                    !IsCovered(allReadings, start, new DateOnly(year, 12, 31))));
        }
        return ToChart(query.Granularity, new DateOnly(firstYear, 1, 1), new DateOnly(lastYear, 12, 31), points);
    }

    /// <summary>The kWh and the cost of every month with data.</summary>
    private async Task<(IReadOnlyDictionary<DateOnly, decimal> Kwh, IReadOnlyDictionary<DateOnly, decimal?> Cost)> LoadMonthsAsync(
        Meter meter, CancellationToken ct)
    {
        var kwh = (await consumption.ListMonthlyUsageAsync(meter.MeterId, null, ct)).ToDictionary(m => m.Month, m => m.Kwh);
        return (kwh, await pricer.PriceMonthsAsync(meter.CategoryCode, kwh, ct));
    }

    private static ChartResponse ToChart(string granularity, DateOnly from, DateOnly to, List<ChartPoint> points)
    {
        var known = points.Where(p => p.Kwh is not null).Select(p => p.Kwh!.Value).ToList();
        return new ChartResponse(
            granularity, from, to, "kWh", points, known.Sum(),
            known.Count == 0 ? null : Math.Round(known.Average(), 3, MidpointRounding.AwayFromZero));
    }

    private bool IsCovered(IReadOnlyList<Reading> orderedReadings, DateOnly from, DateOnly to) =>
        calculator.IsFullyCovered(orderedReadings, calendar.StartOf(from), calendar.StartOf(to.AddDays(1)));

    /// <summary>Null when one of the months has no price, because a partial sum would be misleading.</summary>
    private static decimal? Total(IEnumerable<decimal?> costs) =>
        costs.Aggregate((decimal?)0, (sum, cost) => sum + cost);

    /// <summary>Checks the period after the defaults were filled in.</summary>
    private static void EnsureRange(DateOnly from, DateOnly to, int length = 0, int maxLength = 0, string unit = "")
    {
        new DateRangeQuery { From = from, To = to }.EnsureValid();
        if (length > maxLength)
            throw new BusinessRuleException($"The period is too long: at most {maxLength} {unit}.", ErrorCodes.InvalidDateRange);
    }
}
