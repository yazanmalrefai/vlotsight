using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>The alert history of the user. IAlertChecker creates the alerts.</summary>
public interface IAlertService : IBaseService<Alert>
{
    Task<PagedResponse<AlertResponse>> ListAsync(long userId, AlertListQuery query, CancellationToken ct = default);
}
