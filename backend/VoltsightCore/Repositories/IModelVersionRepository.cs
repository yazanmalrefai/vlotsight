using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="ModelVersion"/>.</summary>
public interface IModelVersionRepository : IRepository<ModelVersion>
{
    /// <summary>
    /// For a transaction that changes model versions: other changes wait until it ends. Reading is still possible.
    /// </summary>
    Task LockForChangeAsync(CancellationToken ct = default);
}
