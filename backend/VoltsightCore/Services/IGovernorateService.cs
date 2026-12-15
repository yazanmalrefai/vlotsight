using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>Business operations for <see cref="Governorate"/>.</summary>
public interface IGovernorateService : IBaseService<Governorate>
{
    /// <summary>The governorate dropdown, sorted by English name.</summary>
    Task<IReadOnlyList<GovernorateResponse>> ListForLookupAsync(CancellationToken ct = default);
}
