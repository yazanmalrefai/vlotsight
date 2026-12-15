using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Consumption;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-12: daily and monthly consumption of the user's meters.</summary>
public interface IDailyConsumptionService : IBaseService<DailyConsumption>
{
    /// <summary>Without a period: the current month until today.</summary>
    Task<IReadOnlyList<DailyConsumptionResponse>> GetDailyAsync(long userId, long meterId, DateRangeQuery period, CancellationToken ct = default);

    /// <summary>The months of a year that have data. Without a year: the current year.</summary>
    Task<IReadOnlyList<MonthlyConsumptionResponse>> GetMonthlyAsync(long userId, long meterId, int? year, CancellationToken ct = default);

    /// <summary>
    /// Brings the stored days in line with the readings and returns the current month's total.
    /// Call it in the same transaction as the change to the readings.
    /// </summary>
    Task<decimal> RebuildAsync(long meterId, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default);
}
