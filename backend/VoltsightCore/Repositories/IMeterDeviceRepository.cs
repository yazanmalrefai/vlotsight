using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="MeterDevice"/>.</summary>
public interface IMeterDeviceRepository : IRepository<MeterDevice>
{
    /// <summary>The connection with this key hash and its meter, tracked, or null when no meter has this key.</summary>
    Task<MeterDevice?> GetByKeyHashAsync(string keyHash, CancellationToken ct = default);
}
