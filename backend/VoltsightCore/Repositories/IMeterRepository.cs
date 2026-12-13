using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Meter"/>.</summary>
public interface IMeterRepository : IRepository<Meter>
{
    Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default);
    Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default);
}
