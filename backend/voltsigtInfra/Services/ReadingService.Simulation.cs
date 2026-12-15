using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-11: readings for a demo meter.</summary>
public partial class ReadingService
{
    private static readonly TimeOnly SimulatedReadingTime = new(20, 0);

    public async Task<SimulationResult> SimulateAsync(long userId, long meterId, SimulateReadingsRequest request, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        if (!meter.IsSimulated)
            throw new BusinessRuleException("Readings can only be simulated for a demo meter.", ErrorCodes.MeterNotSimulated);

        var generated = new List<Reading>();
        Reading? last = null;
        await ChangeReadingsAsync(userId, meterId, async all =>
        {
            last = all.LastOrDefault();
            generated = Generate(meterId, request, last);
            await Repository.AddRangeAsync(generated, ct);
            all.AddRange(generated);
        }, ct);

        var start = last ?? generated[0];
        var end = generated[^1];
        var days = (end.ReadingAt - start.ReadingAt).TotalDays;
        return new SimulationResult(
            generated.Count,
            calendar.DayOf(generated[0].ReadingAt),
            calendar.DayOf(end.ReadingAt),
            days > 0 ? Math.Round((end.ReadingKwh - start.ReadingKwh) / (decimal)days, 3) : 0);
    }

    /// <summary>One reading per day until today. Continues after the last reading; nothing is overwritten.</summary>
    private List<Reading> Generate(long meterId, SimulateReadingsRequest request, Reading? last)
    {
        var today = calendar.Today;
        var day = today.AddDays(1 - request.Days);
        if (last is not null && calendar.DayOf(last.ReadingAt) >= day)
            day = calendar.DayOf(last.ReadingAt).AddDays(1);
        if (day > today)
            throw new ConflictException("The meter already has a reading for today.", ErrorCodes.ReadingsUpToDate);

        var now = ToWholeSecond(calendar.Now);
        var result = new List<Reading>();
        for (var previous = last; day <= today; day = day.AddDays(1))
        {
            var at = calendar.At(day, SimulatedReadingTime);
            if (at > now)
                at = now;   // today, before 20:00

            var kwh = previous is null
                ? Random.Shared.Next(1_000, 20_000)
                : previous.ReadingKwh + Math.Round((decimal)(DailyKwh(request.Profile, day) * (at - previous.ReadingAt).TotalDays), 3);

            previous = new Reading { MeterId = meterId, ReadingKwh = kwh, ReadingAt = at, Source = ReadingSources.Simulated };
            result.Add(previous);
        }
        return result;
    }

    /// <summary>A believable day: more in summer and winter, more at the weekend, and some chance.</summary>
    private static double DailyKwh(string profile, DateOnly day)
    {
        var average = profile switch
        {
            SimulationProfiles.Low => 5.0,      // about 150 kWh a month: tier 1
            SimulationProfiles.High => 23.0,    // about 700 kWh a month: tier 3
            _ => 12.0,                          // about 370 kWh a month: tier 2
        };
        var season = day.Month is 12 or 1 or 2 or 7 or 8 ? 1.15 : 0.95;
        var weekend = day.DayOfWeek is DayOfWeek.Friday or DayOfWeek.Saturday ? 1.1 : 1.0;
        var chance = 0.85 + Random.Shared.NextDouble() * 0.3;
        return average * season * weekend * chance;
    }
}
