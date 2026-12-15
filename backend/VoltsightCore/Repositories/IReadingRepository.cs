using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Reading"/>.</summary>
public interface IReadingRepository : IRepository<Reading>
{
    /// <summary>The newest reading of each meter, by meter id. Meters without readings are left out.</summary>
    Task<IReadOnlyDictionary<long, Reading>> GetLatestByMetersAsync(IReadOnlyCollection<long> meterIds, CancellationToken ct = default);
}
