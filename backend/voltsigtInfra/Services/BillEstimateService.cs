using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-13 to FR-16 and UC-05: shows bills. BillUpdater saves them.</summary>
public class BillEstimateService(
    IBillEstimateRepository repository,
    ITariffVersionRepository tariffs,
    ISubscriberCategoryRepository categories,
    IDailyConsumptionRepository consumption,
    IReadingRepository readings,
    IMeterService meters,
    IBillCalculator calculator,
    IConsumptionCalculator consumptionCalculator,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<BillEstimate>(repository, unitOfWork), IBillEstimateService
{
    protected new IBillEstimateRepository Repository { get; } = repository;

    public async Task<BillEstimateResponse> GetCurrentAsync(long userId, long meterId, CancellationToken ct = default) =>
        await FindCurrentAsync(userId, meterId, ct) ?? throw NoTariff(calendar.Today);

    public async Task<BillSummary?> GetCurrentSummaryAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var bill = await FindCurrentAsync(userId, meterId, ct);
        if (bill is null)
            return null;

        // Without a next tier it is the last tier used, or the only tier when nothing was used.
        var currentTier = bill.NextTier?.CurrentTierNo ?? bill.Lines.LastOrDefault()?.TierNo ?? 1;
        return new BillSummary(bill.TotalJd, currentTier, bill.NextTier?.RemainingKwh);
    }

    public async Task<IReadOnlyList<BillListItemResponse>> ListAsync(long userId, long meterId, int? year, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);

        var bills = await Repository.ListActualAsync(meterId, year ?? calendar.Today.Year, ct);
        var allReadings = await readings.ListByMeterAsync(meterId, ct);

        return bills
            .Select(b => b.ToListItem(consumptionCalculator.IsFullyCovered(
                allReadings, calendar.StartOf(b.PeriodStart), calendar.StartOf(b.PeriodEnd.AddDays(1)))))
            .ToList();
    }

    public async Task<BillEstimateResponse> GetAsync(long userId, long billId, CancellationToken ct = default)
    {
        var bill = await Repository.GetByUserAsync(userId, billId, ct)
            ?? throw new NotFoundException("The bill was not found.", ErrorCodes.BillNotFound);

        // The foreign key guarantees that the tariff exists.
        var tariff = (await tariffs.GetWithDetailsAsync(bill.VersionId, ct))!;
        var result = calculator.Calculate(tariff, await GetCategoryAsync(bill.Meter.CategoryCode, ct), bill.TotalKwh);
        return result.ToResponse(tariff, bill.Meter.CategoryCode, bill.PeriodStart, bill.BillId, bill.MeterId, bill.IsProjection);
    }

    public async Task<BillEstimateResponse> CalculateAsync(CalculateBillRequest request, CancellationToken ct = default)
    {
        var category = await GetCategoryAsync(request.CategoryCode, ct);
        var month = (request.Date ?? calendar.Today).StartOfMonth();
        var tariff = await tariffs.GetInForceAsync(month, ct) ?? throw NoTariff(month);
        var kwh = Math.Round(request.Kwh!.Value, 3, MidpointRounding.AwayFromZero);
        return calculator.Calculate(tariff, category, kwh).ToResponse(tariff, category.CategoryCode, month);
    }

    /// <summary>The bill of the current month, or null when no tariff is in force.</summary>
    private async Task<BillEstimateResponse?> FindCurrentAsync(long userId, long meterId, CancellationToken ct)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        var month = calendar.Today.StartOfMonth();
        if (await tariffs.GetInForceAsync(month, ct) is not { } tariff)
            return null;

        var kwh = (await consumption.ListPeriodAsync(meterId, month, month.EndOfMonth(), ct)).Sum(d => d.Kwh);
        var saved = await Repository.GetActualAsync(meterId, month, ct);
        return calculator.Calculate(tariff, await GetCategoryAsync(meter.CategoryCode, ct), kwh)
            .ToResponse(tariff, meter.CategoryCode, month, saved?.BillId, meterId);
    }

    private async Task<SubscriberCategory> GetCategoryAsync(string code, CancellationToken ct) =>
        await categories.GetByIdAsync([code], ct)
        ?? throw new BusinessRuleException("The selected category does not exist.", ErrorCodes.InvalidReference);

    private static ConflictException NoTariff(DateOnly day) =>
        new($"No electricity tariff is in force for {day.Year:0000}-{day.Month:00}.", ErrorCodes.NoActiveTariff);
}
