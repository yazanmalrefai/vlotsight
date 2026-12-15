using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Consumption;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Core.Validation;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-12: daily and monthly consumption of the user's meters.</summary>
public class DailyConsumptionService(
    IDailyConsumptionRepository repository,
    IReadingRepository readings,
    IMeterService meters,
    IConsumptionCalculator calculator,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<DailyConsumption>(repository, unitOfWork), IDailyConsumptionService
{
    protected new IDailyConsumptionRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<DailyConsumptionResponse>> GetDailyAsync(long userId, long meterId, DateRangeQuery period, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);

        var to = period.To ?? calendar.Today;
        var from = period.From ?? FirstOfMonth(to);
        new DateRangeQuery { From = from, To = to }.EnsureValid();

        return (await Repository.ListPeriodAsync(meterId, from, to, ct)).Select(d => d.ToResponse()).ToList();
    }

    public async Task<IReadOnlyList<MonthlyConsumptionResponse>> GetMonthlyAsync(long userId, long meterId, int? year, CancellationToken ct = default)
    {
        await meters.GetOwnedAsync(userId, meterId, ct);

        var y = year ?? calendar.Today.Year;
        var days = await Repository.ListPeriodAsync(meterId, new DateOnly(y, 1, 1), new DateOnly(y, 12, 31), ct);
        var allReadings = await readings.ListByMeterAsync(meterId, ct);

        return days
            .GroupBy(d => FirstOfMonth(d.Day))
            .Select(month => new MonthlyConsumptionResponse(
                $"{month.Key.Year:0000}-{month.Key.Month:00}",
                month.Sum(d => d.Kwh),
                month.Count(),
                calculator.IsFullyCovered(allReadings, calendar.StartOf(month.Key), calendar.StartOf(month.Key.AddMonths(1)))))
            .ToList();
    }

    public async Task<decimal> RebuildAsync(long meterId, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default)
    {
        var calculated = calculator.CalculateDaily(orderedReadings);
        var stored = (await Repository.ListForUpdateAsync(meterId, ct)).ToDictionary(d => d.Day);

        // Days that did not change are not written again.
        foreach (var day in calculated)
        {
            if (stored.Remove(day.Day, out var existing))
            {
                existing.Kwh = day.Kwh;
                existing.IsInterpolated = day.IsInterpolated;
            }
            else
            {
                await Repository.AddAsync(day, ct);
            }
        }

        // What is left has no consumption any more, e.g. after a reading was deleted.
        foreach (var day in stored.Values)
            Repository.Remove(day);

        await UnitOfWork.SaveChangesAsync(ct);

        var monthStart = FirstOfMonth(calendar.Today);
        return calculated.Where(d => d.Day >= monthStart).Sum(d => d.Kwh);
    }

    private static DateOnly FirstOfMonth(DateOnly day) => new(day.Year, day.Month, 1);
}
