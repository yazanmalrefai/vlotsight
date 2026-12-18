using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="ApplianceReference"/>.</summary>
public interface IApplianceReferenceRepository : IRepository<ApplianceReference>
{
    /// <summary>The references, of one type or of all types (null), ordered by type, brand, model and power.</summary>
    Task<IReadOnlyList<ApplianceReference>> ListByTypeAsync(string? applianceType, CancellationToken ct = default);

    /// <summary>
    /// True when another reference has the same type, brand and model (upper or lower case does not matter).
    /// <paramref name="exceptRefId"/> is the reference being changed.
    /// </summary>
    Task<bool> ExistsAsync(string applianceType, string? brand, string? model, long? exceptRefId, CancellationToken ct = default);
}
