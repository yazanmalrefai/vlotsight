using VoltSight.Core.DTOs.Consumption;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="DailyConsumption"/>.</summary>
public interface IDailyConsumptionRepository : IRepository<DailyConsumption>
{
    /// <summary>The days of a meter from <paramref name="from"/> to <paramref name="to"/> (both included), oldest first.</summary>
    Task<IReadOnlyList<DailyConsumption>> ListPeriodAsync(long meterId, DateOnly from, DateOnly to, CancellationToken ct = default);

    /// <summary>All days of a meter, tracked, so that changes to them are saved.</summary>
    Task<IReadOnlyList<DailyConsumption>> ListForUpdateAsync(long meterId, CancellationToken ct = default);

    /// <summary>The total of every month that has data. Null means: of all meters / from the beginning.</summary>
    Task<IReadOnlyList<MonthlyUsage>> ListMonthlyUsageAsync(long? meterId, DateOnly? from, CancellationToken ct = default);
}
