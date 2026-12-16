using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Alert"/>.</summary>
public interface IAlertRepository : IRepository<Alert>
{
    /// <summary>The alerts of a meter from that moment on.</summary>
    Task<IReadOnlyList<Alert>> ListSinceAsync(long meterId, DateTimeOffset since, CancellationToken ct = default);

    /// <summary>
    /// One page of the user's alerts with rule, meter, user and notification, newest first, and the total number.
    /// Null means: of all meters.
    /// </summary>
    Task<(IReadOnlyList<Alert> Items, int TotalCount)> GetPageAsync(
        long userId, long? meterId, int page, int pageSize, CancellationToken ct = default);
}
