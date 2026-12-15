using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Reading"/>.</summary>
public interface IReadingRepository : IRepository<Reading>
{
    /// <summary>The newest reading of each meter, by meter id. Meters without readings are left out.</summary>
    Task<IReadOnlyDictionary<long, Reading>> GetLatestByMetersAsync(IReadOnlyCollection<long> meterIds, CancellationToken ct = default);

    /// <summary>All readings of a meter, oldest first.</summary>
    Task<IReadOnlyList<Reading>> ListByMeterAsync(long meterId, CancellationToken ct = default);

    /// <summary>One page, newest first, with the total number of matches. <paramref name="before"/> is not included.</summary>
    Task<(IReadOnlyList<Reading> Items, int TotalCount)> GetPageAsync(
        long meterId, DateTimeOffset? from, DateTimeOffset? before, int page, int pageSize, CancellationToken ct = default);
}
