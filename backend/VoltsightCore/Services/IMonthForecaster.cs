using VoltSight.Core.DTOs.Forecasts;

namespace VoltSight.Core.Services;

/// <summary>FR-19: calculates the kWh of a whole month. Works without a database, so it can be tested alone.</summary>
public interface IMonthForecaster
{
    /// <param name="model">The active model.</param>
    /// <param name="asOf">The last complete day.</param>
    /// <param name="last30Days">The kWh of the 30 days that end on asOf, oldest first.</param>
    MonthForecast FromModel(IForecastModel model, DateOnly asOf, IReadOnlyList<decimal> last30Days);

    /// <summary>UC-05: continues with the average of the known days. Days without data count as remaining days.</summary>
    /// <param name="month">Any day of the month.</param>
    /// <param name="knownDays">The kWh of the complete days of this month, at least one.</param>
    MonthForecast FromAverage(DateOnly month, IReadOnlyList<decimal> knownDays);
}
