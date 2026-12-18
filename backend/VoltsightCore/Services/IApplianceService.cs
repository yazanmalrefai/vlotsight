using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-23 (optional): the appliances of the user's meters, with their estimated use.</summary>
public interface IApplianceService : IBaseService<Appliance>
{
    Task<IReadOnlyList<ApplianceResponse>> ListAsync(long userId, long meterId, CancellationToken ct = default);

    Task<ApplianceResponse> AddAsync(long userId, long meterId, ApplianceRequest request, CancellationToken ct = default);

    Task<ApplianceResponse> ChangeAsync(long userId, long applianceId, ApplianceRequest request, CancellationToken ct = default);

    Task RemoveAsync(long userId, long applianceId, CancellationToken ct = default);
}
