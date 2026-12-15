using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Extensions;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-19: known kWh + expected kWh per day × remaining days.</summary>
public class MonthForecaster : IMonthForecaster
{
    /// <summary>
    /// The range of the daily average: ±40% of the remaining use. Measured on real homes (2024 and 2025),
    /// about 9 of 10 months ended inside it, except in the last days of a month.
    /// </summary>
    private const decimal AverageMargin = 0.4m;

    public MonthForecast FromModel(IForecastModel model, DateOnly asOf, IReadOnlyList<decimal> last30Days)
    {
        var daysInMonth = asOf.EndOfMonth().Day;
        var daysLeft = daysInMonth - asOf.Day;
        var used = last30Days.TakeLast(asOf.Day).Sum();

        var rates = model.Predict(new ForecastFeatures(
            asOf.Day, daysLeft, asOf.Month, daysInMonth,
            (double)used, (double)(used / asOf.Day),
            (double)last30Days.TakeLast(7).Average(), (double)last30Days.Average()));

        return Add(used, daysLeft, (decimal)rates.Low, (decimal)rates.Predicted, (decimal)rates.High);
    }

    public MonthForecast FromAverage(DateOnly month, IReadOnlyList<decimal> knownDays)
    {
        var average = knownDays.Average();
        return Add(
            knownDays.Sum(), month.EndOfMonth().Day - knownDays.Count,
            average * (1 - AverageMargin), average, average * (1 + AverageMargin));
    }

    private static MonthForecast Add(decimal used, int daysLeft, decimal low, decimal predicted, decimal high)
    {
        decimal Total(decimal perDay) => Math.Round(used + perDay * daysLeft, 3, MidpointRounding.AwayFromZero);
        return new MonthForecast(Total(low), Total(predicted), Total(high));
    }
}
