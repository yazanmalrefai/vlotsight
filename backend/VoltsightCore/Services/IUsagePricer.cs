namespace VoltSight.Core.Services;

/// <summary>Calculates what kWh cost, for charts and comparisons. Saves nothing.</summary>
public interface IUsagePricer
{
    /// <summary>
    /// The bill of each month. Keys are the first days of the months.
    /// The price is null when no tariff was in force in that month.
    /// </summary>
    Task<IReadOnlyDictionary<DateOnly, decimal?>> PriceMonthsAsync(
        string categoryCode, IReadOnlyDictionary<DateOnly, decimal> kwhByMonth, CancellationToken ct = default);
}
