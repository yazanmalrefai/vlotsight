using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>
/// Data access for <see cref="TariffVersion"/>. "Published" means ACTIVE or ARCHIVED: an archived version
/// is still used for the months before its EffectiveTo.
/// </summary>
public interface ITariffVersionRepository : IRepository<TariffVersion>
{
    /// <summary>The published version of that day with its tiers, deductions and charges, or null.</summary>
    Task<TariffVersion?> GetInForceAsync(DateOnly day, CancellationToken ct = default);

    /// <summary>One version with its tiers, deductions and charges, tracked, so that changes to it are saved.</summary>
    Task<TariffVersion?> GetWithDetailsAsync(long versionId, CancellationToken ct = default);

    /// <summary>All published versions with their tiers, deductions and charges.</summary>
    Task<IReadOnlyList<TariffVersion>> ListPublishedAsync(CancellationToken ct = default);

    /// <summary>All versions, newest first, without details.</summary>
    Task<IReadOnlyList<TariffVersion>> ListNewestFirstAsync(CancellationToken ct = default);

    /// <summary>
    /// For a transaction that changes tariffs: other changes and bill calculations wait until it ends.
    /// Call it before reading the tariff.
    /// </summary>
    Task LockForChangeAsync(CancellationToken ct = default);

    /// <summary>
    /// For a transaction that calculates bills: a tariff cannot be activated until it ends.
    /// Transactions that calculate bills do not wait for each other.
    /// </summary>
    Task LockForBillsAsync(CancellationToken ct = default);
}
