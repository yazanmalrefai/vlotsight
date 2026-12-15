using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Meter"/>. Company, governorate and household profile are loaded with it.</summary>
public interface IMeterRepository : IRepository<Meter>
{
    Task<IReadOnlyList<Meter>> ListByUserAsync(long userId, CancellationToken ct = default);

    /// <summary>The meter, or null if it does not exist or belongs to someone else.</summary>
    Task<Meter?> GetByUserAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>
    /// Makes other changes to this meter's readings wait until the current transaction ends.
    /// Call it inside IUnitOfWork.ExecuteInTransactionAsync.
    /// </summary>
    Task LockAsync(long meterId, CancellationToken ct = default);

    Task<bool> UserHasSubsidizedMeterAsync(long userId, CancellationToken ct = default);

    /// <summary>True if the company already has this meter number on a meter other than <paramref name="exceptMeterId"/>.</summary>
    Task<bool> NumberExistsAsync(long companyId, string meterNumber, long? exceptMeterId = null, CancellationToken ct = default);
}
