using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="BillEstimate"/>. Actual bills have IsProjection = false, forecasts true.</summary>
public interface IBillEstimateRepository : IRepository<BillEstimate>
{
    /// <summary>The bill with its meter, only if the meter belongs to the user.</summary>
    Task<BillEstimate?> GetByUserAsync(long userId, long billId, CancellationToken ct = default);

    /// <summary>The actual bill of the month that starts on <paramref name="month"/>.</summary>
    Task<BillEstimate?> GetActualAsync(long meterId, DateOnly month, CancellationToken ct = default);

    /// <summary>The actual bills of a year, newest first.</summary>
    Task<IReadOnlyList<BillEstimate>> ListActualAsync(long meterId, int year, CancellationToken ct = default);

    /// <summary>
    /// Actual bills with their lines, tracked, so that changes to them are saved.
    /// Null means: of all meters / from the beginning.
    /// </summary>
    Task<IReadOnlyList<BillEstimate>> ListActualForUpdateAsync(long? meterId, DateOnly? from, CancellationToken ct = default);

    /// <summary>The forecast of a month with its lines, tracked, so that changes to it are saved.</summary>
    Task<BillEstimate?> GetProjectionForUpdateAsync(long meterId, DateOnly month, CancellationToken ct = default);
}
