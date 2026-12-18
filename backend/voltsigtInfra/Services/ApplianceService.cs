using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-23 (optional): the user's appliances, their estimated use and the comparison with a reference model.</summary>
public class ApplianceService(
    IApplianceRepository repository,
    IApplianceReferenceRepository referenceRepository,
    IMeterService meters,
    IDailyConsumptionService consumption,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<Appliance>(repository, unitOfWork), IApplianceService
{
    protected new IApplianceRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<ApplianceResponse>> ListAsync(long userId, long meterId, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);
        var lastMonthKwh = await LastMonthKwhAsync(userId, meterId, ct);
        return (await Repository.ListByMeterAsync(meterId, ct)).Select(a => a.ToResponse(lastMonthKwh)).ToList();
    }

    public async Task<ApplianceResponse> AddAsync(long userId, long meterId, ApplianceRequest request, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);
        var appliance = new Appliance { MeterId = meterId };
        await FillAsync(appliance, request, ct);
        await Repository.AddAsync(appliance, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return appliance.ToResponse(await LastMonthKwhAsync(userId, meterId, ct));
    }

    public async Task<ApplianceResponse> ChangeAsync(long userId, long applianceId, ApplianceRequest request, CancellationToken ct = default)
    {
        var appliance = await GetOwnedAsync(userId, applianceId, ct);
        await FillAsync(appliance, request, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return appliance.ToResponse(await LastMonthKwhAsync(userId, appliance.MeterId, ct));
    }

    public async Task RemoveAsync(long userId, long applianceId, CancellationToken ct = default)
    {
        Repository.Remove(await GetOwnedAsync(userId, applianceId, ct));
        await UnitOfWork.SaveChangesAsync(ct);
    }

    private async Task<Appliance> GetOwnedAsync(long userId, long applianceId, CancellationToken ct) =>
        await Repository.GetByUserAsync(userId, applianceId, ct)
        ?? throw new NotFoundException("The appliance was not found.", ErrorCodes.ApplianceNotFound);

    /// <summary>Copies the request. Without a power, the reference model's power is used.</summary>
    private async Task FillAsync(Appliance appliance, ApplianceRequest request, CancellationToken ct)
    {
        ApplianceReference? reference = null;
        if (request.RefId is { } refId)
        {
            reference = await referenceRepository.GetByIdAsync([refId], ct)
                ?? throw new BusinessRuleException("The selected reference appliance does not exist.", ErrorCodes.InvalidReference);
            if (reference.ApplianceType != request.ApplianceType)
                throw new BusinessRuleException("The selected reference appliance is of another type.", ErrorCodes.InvalidReference);
        }

        appliance.ApplianceType = request.ApplianceType;
        appliance.RefId = reference?.RefId;
        appliance.Reference = reference;
        appliance.RatedPowerW = Math.Round(request.RatedPowerW ?? reference!.RatedPowerW, 3, MidpointRounding.AwayFromZero);
        appliance.HoursPerDay = Math.Round(request.HoursPerDay!.Value, 2, MidpointRounding.AwayFromZero);
    }

    /// <summary>What the meter used last month, or null when that month is not complete.</summary>
    private async Task<decimal?> LastMonthKwhAsync(long userId, long meterId, CancellationToken ct)
    {
        var lastMonth = calendar.Today.StartOfMonth().AddMonths(-1);
        var label = $"{lastMonth.Year:0000}-{lastMonth.Month:00}";
        var month = (await consumption.GetMonthlyAsync(userId, meterId, lastMonth.Year, ct))
            .FirstOrDefault(m => m.Month == label && m.IsComplete);
        return month?.Kwh;
    }
}
