using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>The alert history. AlertChecker creates the alerts.</summary>
public class AlertService(IAlertRepository repository, IMeterService meters, IJordanCalendar calendar, IUnitOfWork unitOfWork)
    : BaseService<Alert>(repository, unitOfWork), IAlertService
{
    protected new IAlertRepository Repository { get; } = repository;

    public async Task<PagedResponse<AlertResponse>> ListAsync(long userId, AlertListQuery query, CancellationToken ct = default)
    {
        if (query.MeterId is { } meterId)
            await meters.GetOwnedAsync(userId, meterId, ct);

        var (items, total) = await Repository.GetPageAsync(userId, query.MeterId, query.Page, query.PageSize, ct);
        return new PagedResponse<AlertResponse>(
            items.Select(a => a.ToResponse(calendar.DayOf(a.TriggeredAt))).ToList(), query.Page, query.PageSize, total);
    }
}
