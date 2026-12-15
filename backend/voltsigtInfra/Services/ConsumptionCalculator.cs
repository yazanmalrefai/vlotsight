using VoltSight.Core.Entities;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

public class ConsumptionCalculator(IJordanCalendar calendar) : IConsumptionCalculator
{
    public IReadOnlyList<DailyConsumption> CalculateDaily(IReadOnlyList<Reading> readings)
    {
        var kwhByDay = new SortedDictionary<DateOnly, decimal>();

        for (var i = 1; i < readings.Count; i++)
        {
            if (!readings[i].IsReplacement)
                Spread(readings[i - 1], readings[i], kwhByDay);
        }

        var readingDays = readings.Select(r => calendar.DayOf(r.ReadingAt)).ToHashSet();
        return kwhByDay
            .Select(x => new DailyConsumption
            {
                MeterId = readings[0].MeterId,
                Day = x.Key,
                Kwh = x.Value,
                IsInterpolated = !readingDays.Contains(x.Key),
            })
            .ToList();
    }

    public bool IsFullyCovered(IReadOnlyList<Reading> readings, DateTimeOffset start, DateTimeOffset end)
    {
        if (readings.Count == 0 || readings[0].ReadingAt > start || readings[^1].ReadingAt < end)
            return false;

        for (var i = 1; i < readings.Count; i++)
        {
            if (readings[i].IsReplacement && readings[i - 1].ReadingAt < end && readings[i].ReadingAt > start)
                return false;
        }
        return true;
    }

    /// <summary>Splits the consumption between two readings over the days, in proportion to time.</summary>
    private void Spread(Reading from, Reading to, SortedDictionary<DateOnly, decimal> kwhByDay)
    {
        var total = to.ReadingKwh - from.ReadingKwh;
        var duration = (to.ReadingAt - from.ReadingAt).Ticks;
        var assigned = 0m;

        for (var day = calendar.DayOf(from.ReadingAt); ; day = day.AddDays(1))
        {
            var dayEnd = calendar.StartOf(day.AddDays(1));
            var end = dayEnd < to.ReadingAt ? dayEnd : to.ReadingAt;

            // Rounding the running total (not each day) keeps the sum equal to the meter's difference.
            var elapsed = (end - from.ReadingAt).Ticks;
            var runningTotal = Math.Round(total * elapsed / duration, 3, MidpointRounding.AwayFromZero);
            kwhByDay[day] = kwhByDay.GetValueOrDefault(day) + runningTotal - assigned;
            assigned = runningTotal;

            if (end == to.ReadingAt)
                return;
        }
    }
}
