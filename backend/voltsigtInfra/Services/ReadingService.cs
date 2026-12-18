using System.Globalization;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Core.Validation;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// FR-09, FR-10 and UC-04: the readings of the user's meters. FR-11 is in ReadingService.Simulation.cs,
/// the readings of the meter simulator in ReadingService.Device.cs.
/// </summary>
public partial class ReadingService(
    IReadingRepository repository,
    IMeterRepository meterRepository,
    IMeterDeviceRepository devices,
    IMeterService meters,
    IDailyConsumptionService consumption,
    IBillUpdater billUpdater,
    IBillEstimateService bills,
    IAlertChecker alertChecker,
    IPushQueue pushQueue,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<Reading>(repository, unitOfWork), IReadingService
{
    /// <summary>Phone clocks are not exact, so a reading may be slightly ahead of the server.</summary>
    private static readonly TimeSpan ClockTolerance = TimeSpan.FromMinutes(5);
    private const int MaxAgeYears = 5;

    protected new IReadingRepository Repository { get; } = repository;

    public async Task<PagedResponse<ReadingResponse>> ListAsync(long userId, long meterId, ReadingListQuery query, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);
        query.EnsureValid();

        DateTimeOffset? from = query.From is { } first ? calendar.StartOf(first) : null;
        DateTimeOffset? before = query.To is { } last ? calendar.StartOf(last.AddDays(1)) : null;

        var (items, total) = await Repository.GetPageAsync(meterId, from, before, query.Page, query.PageSize, ct);
        return new PagedResponse<ReadingResponse>(items.Select(r => r.ToResponse()).ToList(), query.Page, query.PageSize, total);
    }

    public async Task<ReadingResult> AddAsAdminAsync(long meterId, AddReadingRequest request, CancellationToken ct = default) =>
        await AddAsync(await OwnerOfAsync(meterId, ct), meterId, request, ct);

    public async Task RemoveAsAdminAsync(long meterId, long readingId, CancellationToken ct = default) =>
        await RemoveAsync(await OwnerOfAsync(meterId, ct), meterId, readingId, ct);

    /// <summary>The user who owns the meter, so an administrator's change is checked and billed as the owner's.</summary>
    private async Task<long> OwnerOfAsync(long meterId, CancellationToken ct) =>
        (await meterRepository.GetByIdAsync([meterId], ct))?.UserId
        ?? throw new NotFoundException("The meter was not found.", ErrorCodes.MeterNotFound);

    private async Task<ReadingResult> AddAsync(long userId, long meterId, AddReadingRequest request, CancellationToken ct)
    {
        var reading = new Reading
        {
            MeterId = meterId,
            ReadingKwh = Math.Round(request.ReadingKwh!.Value, 3, MidpointRounding.AwayFromZero),
            ReadingAt = ToWholeSecond(request.ReadingAt!.Value),
            Source = ReadingSources.Manual,
            IsReplacement = request.IsReplacement,
        };
        EnsureAcceptableTime(reading.ReadingAt);

        Reading? previous = null;
        var (monthToDate, alerts) = await ChangeReadingsAsync(userId, meterId, async all =>
        {
            previous = all.LastOrDefault(r => r.ReadingAt < reading.ReadingAt);
            EnsureFits(reading, previous, all);
            await Repository.AddAsync(reading, ct);
            all.Add(reading);
        }, ct);

        var sinceLast = previous is null || reading.IsReplacement ? (decimal?)null : reading.ReadingKwh - previous.ReadingKwh;
        var bill = await bills.GetCurrentSummaryAsync(userId, meterId, ct);
        return new ReadingResult(reading.ToResponse(), sinceLast, monthToDate, bill, alerts);
    }

    private Task RemoveAsync(long userId, long meterId, long readingId, CancellationToken ct) =>
        ChangeReadingsAsync(userId, meterId, all =>
        {
            var i = all.FindIndex(r => r.ReadingId == readingId);
            if (i < 0)
                throw new NotFoundException("The reading was not found.", ErrorCodes.ReadingNotFound);

            // Without this reading, the next one would look like a decrease.
            if (i > 0 && i < all.Count - 1 && !all[i + 1].IsReplacement && all[i + 1].ReadingKwh < all[i - 1].ReadingKwh)
                throw new BusinessRuleException(
                    "This reading marks a meter replacement. Delete the readings after it first.", ErrorCodes.ReadingMarksReplacement);

            Repository.Remove(all[i]);
            all.RemoveAt(i);
            return Task.CompletedTask;
        }, ct, deleted: true);

    /// <summary>
    /// Changes a meter's readings and updates its consumption, bills and alerts in one transaction.
    /// Returns the current month's total and the new alerts.
    /// The meter is locked first, so two changes at the same moment run one after the other.
    /// </summary>
    private async Task<(decimal MonthToDateKwh, IReadOnlyList<TriggeredAlert> Alerts)> ChangeReadingsAsync(
        long userId, long meterId, Func<List<Reading>, Task> change, CancellationToken ct, bool deleted = false)
    {
        var monthToDate = 0m;
        IReadOnlyList<Alert> alerts = [];
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            await meterRepository.LockAsync(meterId, token);
            var meter = await meters.GetOwnedAsync(userId, meterId, token);

            var all = (await Repository.ListByMeterAsync(meterId, token)).ToList();
            await change(all);
            await UnitOfWork.SaveChangesAsync(token);

            var ordered = all.OrderBy(r => r.ReadingAt).ToList();
            monthToDate = await consumption.RebuildAsync(meterId, ordered, token);
            await billUpdater.UpdateMeterAsync(meterId, token);

            if (deleted)
                await alertChecker.WithdrawAsync(meter, ordered, token);
            else
                alerts = await alertChecker.CheckAsync(meter, ordered, token);
        }, ct);

        // Only after the commit: a push cannot be taken back.
        foreach (var alert in alerts)
            pushQueue.Enqueue(alert.Notification!.NotificationId);
        return (monthToDate, alerts.Select(a => a.ToTriggered()).ToList());
    }

    private void EnsureAcceptableTime(DateTimeOffset at)
    {
        if (at > calendar.Now + ClockTolerance)
            throw new BusinessRuleException("The reading time is in the future.", ErrorCodes.ReadingInFuture);
        if (at < calendar.Now.AddYears(-MaxAgeYears))
            throw new BusinessRuleException($"The reading is more than {MaxAgeYears} years old.", ErrorCodes.ReadingTooOld);
    }

    /// <summary>FR-10: the number may not go down, compared with the readings before and after it.</summary>
    private static void EnsureFits(Reading reading, Reading? previous, List<Reading> all)
    {
        if (all.Any(r => r.ReadingAt == reading.ReadingAt))
            throw new ConflictException("A reading already exists at this time.", ErrorCodes.ReadingDuplicateTime);

        if (!reading.IsReplacement && previous is not null && reading.ReadingKwh < previous.ReadingKwh)
            throw new BusinessRuleException(
                $"The reading is lower than the previous reading ({Format(previous.ReadingKwh)}). Was the meter replaced?",
                ErrorCodes.ReadingDecreased);

        var next = all.FirstOrDefault(r => r.ReadingAt > reading.ReadingAt);
        if (next is { IsReplacement: false } && reading.ReadingKwh > next.ReadingKwh)
            throw new BusinessRuleException(
                $"The reading is higher than the next reading ({Format(next.ReadingKwh)}).", ErrorCodes.ReadingAboveNext);
    }

    private static DateTimeOffset ToWholeSecond(DateTimeOffset at) =>
        DateTimeOffset.FromUnixTimeSeconds(at.ToUnixTimeSeconds());

    private static string Format(decimal kwh) => kwh.ToString("0.000", CultureInfo.InvariantCulture);
}
