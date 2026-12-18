using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-25: the reference appliances. Users read them; administrators manage them.</summary>
public interface IApplianceReferenceService : IBaseService<ApplianceReference>
{
    Task<IReadOnlyList<ApplianceReferenceResponse>> ListAsync(string? applianceType, CancellationToken ct = default);

    Task<ApplianceReferenceResponse> AddAsync(ApplianceReferenceRequest request, CancellationToken ct = default);

    Task<ApplianceReferenceResponse> ChangeAsync(long refId, ApplianceReferenceRequest request, CancellationToken ct = default);

    /// <summary>The user appliances that used it keep their own power; only the link is removed.</summary>
    Task RemoveAsync(long refId, CancellationToken ct = default);
}
