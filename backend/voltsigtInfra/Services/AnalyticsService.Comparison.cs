using System.Globalization;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Analytics;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-18: compares two periods.</summary>
public partial class AnalyticsService
{
    /// <summary>A change up to this percentage counts as "the same".</summary>
    private const decimal SamePercent = 2m;

    private readonly record struct Period(DateOnly From, DateOnly To);

    public async Task<ComparisonResponse> CompareAsync(long userId, long meterId, ComparisonQuery query, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        var allReadings = await readings.ListByMeterAsync(meterId, ct);

        var (a, b) = query.HasDates
            ? (new Period(query.AFrom!.Value, query.ATo!.Value), new Period(query.BFrom!.Value, query.BTo!.Value))
            : ThisMonthAnd(query.Preset == ComparisonPresets.ThisMonthVsSameMonthLastYear ? 12 : 1, allReadings);
        EnsureRange(a.From, a.To);
        EnsureRange(b.From, b.To);

        var periodA = await MeasureAsync(meter, a, allReadings, ct);
        var periodB = await MeasureAsync(meter, b, allReadings, ct);

        var difference = periodA.Kwh - periodB.Kwh;
        decimal? percent = periodB.Kwh == 0 ? null : difference / periodB.Kwh * 100;
        return new ComparisonResponse(
            periodA, periodB, difference,
            percent is null ? null : Math.Round(percent.Value, 2, MidpointRounding.AwayFromZero),
            FindTrend(difference, percent));
    }

    /// <summary>
    /// This month and the month some months earlier, with the same number of days so that the comparison is fair.
    /// Only complete days count: the day of the last reading is usually not finished.
    /// </summary>
    private (Period A, Period B) ThisMonthAnd(int monthsEarlier, IReadOnlyList<Reading> allReadings)
    {
        var start = calendar.Today.StartOfMonth();
        var lastCompleteDay = allReadings.Count == 0 ? start.AddDays(-1) : calendar.DayOf(allReadings[^1].ReadingAt).AddDays(-1);
        if (lastCompleteDay < start)
            throw new NotEnoughDataException("There is no complete day with readings this month yet.", ErrorCodes.NotEnoughData);

        var otherStart = start.AddMonths(-monthsEarlier);
        var days = Math.Min(lastCompleteDay.Day, otherStart.EndOfMonth().Day);
        return (new Period(start, start.AddDays(days - 1)), new Period(otherStart, otherStart.AddDays(days - 1)));
    }

    private async Task<ComparisonPeriod> MeasureAsync(Meter meter, Period period, IReadOnlyList<Reading> allReadings, CancellationToken ct)
    {
        var label = Describe(period);
        var days = await consumption.ListPeriodAsync(meter.MeterId, period.From, period.To, ct);
        if (days.Count == 0)
            throw new NotEnoughDataException($"There is no consumption data for {label}.", ErrorCodes.NotEnoughData);

        // The tiers start again every month, so each month is priced alone.
        var kwhByMonth = days.GroupBy(d => d.Day.StartOfMonth()).ToDictionary(m => m.Key, m => m.Sum(d => d.Kwh));
        var costs = await pricer.PriceMonthsAsync(meter.CategoryCode, kwhByMonth, ct);

        var kwh = days.Sum(d => d.Kwh);
        return new ComparisonPeriod(
            label, period.From, period.To, kwh, Total(costs.Values),
            Math.Round(kwh / days.Count, 3, MidpointRounding.AwayFromZero),
            IsCovered(allReadings, period.From, period.To));
    }

    private static string FindTrend(decimal difference, decimal? percent)
    {
        if (difference == 0 || (percent is not null && Math.Abs(percent.Value) <= SamePercent))
            return Trends.Same;
        return difference > 0 ? Trends.Up : Trends.Down;
    }

    /// <summary>"Dec 2026", "Dec 2026 (1–14)", "14 Dec 2026" or "1 Nov 2026 – 14 Dec 2026".</summary>
    private static string Describe(Period p)
    {
        if (p.From == p.To)
            return Format(p.From, "d MMM yyyy");
        if (p.From.StartOfMonth() != p.To.StartOfMonth())
            return $"{Format(p.From, "d MMM yyyy")} – {Format(p.To, "d MMM yyyy")}";

        var month = Format(p.From, "MMM yyyy");
        return p.From == p.From.StartOfMonth() && p.To == p.To.EndOfMonth() ? month : $"{month} ({p.From.Day}–{p.To.Day})";
    }

    private static string Format(DateOnly day, string format) => day.ToString(format, CultureInfo.InvariantCulture);
}
