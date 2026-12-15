using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>Prices each month with the tariff of that month, exactly like the saved bills.</summary>
public class UsagePricer(
    ITariffVersionRepository tariffs,
    ISubscriberCategoryRepository categories,
    IBillCalculator calculator) : IUsagePricer
{
    public async Task<IReadOnlyDictionary<DateOnly, decimal?>> PriceMonthsAsync(
        string categoryCode, IReadOnlyDictionary<DateOnly, decimal> kwhByMonth, CancellationToken ct = default)
    {
        var published = await tariffs.ListPublishedAsync(ct);
        // The foreign key of the meter guarantees that the category exists.
        var category = (await categories.GetByIdAsync([categoryCode], ct))!;

        return kwhByMonth.ToDictionary(
            month => month.Key,
            month => published.InForceOn(month.Key) is { } tariff
                ? calculator.Calculate(tariff, category, month.Value).TotalJd
                : (decimal?)null);
    }
}
