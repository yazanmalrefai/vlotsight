using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Services;

/// <summary>
/// A simple model of a Jordanian home, hour by hour. The day totals are the same as the demo history of the API:
/// LOW 5, TYPICAL 12, HIGH 23 kWh a day, 15 % more in Dec–Feb and Jul–Aug (heating, air conditioning),
/// 10 % more on Friday and Saturday. Within a day the use follows <see cref="HourShape"/>, with ±15 % noise per hour.
/// </summary>
public class HouseholdUsageModel(IClock clock) : IUsageModel
{
    /// <summary>
    /// The share of each hour (Jordan time, 0 to 23) in a day: low at night, a morning peak, the highest in the evening.
    /// The 24 numbers add up to 24, so a day still has its total.
    /// </summary>
    private static readonly double[] HourShape = Normalize(
    [
        0.45, 0.40, 0.38, 0.38, 0.40, 0.50,   // 00–05 night: fridge and water heater
        0.85, 1.20, 1.10, 0.85, 0.80, 0.85,   // 06–11 morning
        0.95, 1.00, 0.95, 0.90, 1.05, 1.40,   // 12–17 afternoon
        1.75, 1.90, 1.85, 1.60, 1.20, 0.75,   // 18–23 evening: lights, TV, cooking
    ]);

    public decimal KwhBetween(string profile, DateTimeOffset from, DateTimeOffset to)
    {
        var total = 0.0;
        for (var start = from; start < to;)
        {
            // Up to the start of the next hour, or the end: each piece has one hour of the day.
            var end = start.AddTicks(TimeSpan.TicksPerHour - start.UtcTicks % TimeSpan.TicksPerHour);
            if (end > to)
                end = to;
            total += KwhPerHour(profile, clock.ToJordan(start)) * (end - start).TotalHours;
            start = end;
        }
        return Math.Round((decimal)total, 3, MidpointRounding.AwayFromZero);
    }

    private static double KwhPerHour(string profile, DateTimeOffset jordanTime)
    {
        var perDay = profile switch
        {
            UsageProfiles.Low => 5.0,
            UsageProfiles.High => 23.0,
            _ => 12.0,
        };
        var season = jordanTime.Month is 12 or 1 or 2 or 7 or 8 ? 1.15 : 0.95;
        var weekend = jordanTime.DayOfWeek is DayOfWeek.Friday or DayOfWeek.Saturday ? 1.1 : 1.0;
        var noise = 0.85 + Random.Shared.NextDouble() * 0.3;
        return perDay / 24 * HourShape[jordanTime.Hour] * season * weekend * noise;
    }

    private static double[] Normalize(double[] shape) => shape.Select(x => x * 24 / shape.Sum()).ToArray();
}
