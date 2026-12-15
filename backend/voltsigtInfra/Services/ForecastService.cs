using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-19 and UC-05: the forecast of the current month.</summary>
public class ForecastService(
    IMeterService meters,
    IMeterRepository meterRepository,
    IReadingRepository readings,
    IDailyConsumptionRepository consumption,
    ITariffVersionRepository tariffs,
    ISubscriberCategoryRepository categories,
    IModelVersionRepository models,
    IBillEstimateRepository bills,
    IForecastModelStore modelStore,
    IMonthForecaster forecaster,
    IConsumptionCalculator calculator,
    IBillCalculator billCalculator,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork) : IForecastService
{
    private const int MinDays = 3;

    /// <summary>The model needs this many days in a row.</summary>
    private const int ModelDays = 30;

    public async Task<ForecastResponse> GetAsync(long userId, long meterId, CancellationToken ct = default)
    {
        ForecastResponse response = null!;
        await unitOfWork.ExecuteInTransactionAsync(async token =>
        {
            // Two requests at the same moment must not save two forecasts, and the readings must not change meanwhile.
            await meterRepository.LockAsync(meterId, token);
            var meter = await meters.GetOwnedAsync(userId, meterId, token);
            await tariffs.LockForBillsAsync(token);
            response = await ForecastAsync(meter, token);
        }, ct);
        return response;
    }

    private async Task<ForecastResponse> ForecastAsync(Meter meter, CancellationToken ct)
    {
        var month = calendar.Today.StartOfMonth();
        var allReadings = await readings.ListByMeterAsync(meter.MeterId, ct);

        // The day of the last reading is usually not finished, so the forecast starts from the day before it.
        var asOf = allReadings.Count == 0 ? month.AddDays(-1) : calendar.DayOf(allReadings[^1].ReadingAt).AddDays(-1);
        var first = asOf.AddDays(1 - ModelDays);
        var days = await consumption.ListPeriodAsync(meter.MeterId, first < month ? first : month, month.EndOfMonth(), ct);

        var complete = days
            .Where(d => d.Day >= month && d.Day <= asOf && IsCovered(allReadings, d.Day, d.Day))
            .Select(d => d.Kwh)
            .ToList();
        if (complete.Count < MinDays)
            throw new NotEnoughDataException(
                $"A forecast needs {MinDays} complete days with readings this month; there are {complete.Count}.", ErrorCodes.NotEnoughData);

        var tariff = await tariffs.GetInForceAsync(month, ct)
            ?? throw new ConflictException("No electricity tariff is in force this month.", ErrorCodes.NoActiveTariff);
        // The foreign key of the meter guarantees that the category exists.
        var category = (await categories.GetByIdAsync([meter.CategoryCode], ct))!;

        var (version, model) = IsCovered(allReadings, first, asOf) ? await FindActiveModelAsync(ct) : default;
        var forecast = model is null
            ? forecaster.FromAverage(month, complete)
            : forecaster.FromModel(model, asOf, days.Where(d => d.Day >= first && d.Day <= asOf).Select(d => d.Kwh).ToList());

        // The month cannot end below what was already used, including the unfinished day.
        var used = days.Where(d => d.Day >= month).Sum(d => d.Kwh);
        var low = billCalculator.Calculate(tariff, category, Math.Max(forecast.LowKwh, used));
        var predicted = billCalculator.Calculate(tariff, category, Math.Max(forecast.PredictedKwh, used));
        var high = billCalculator.Calculate(tariff, category, Math.Max(forecast.HighKwh, used));

        // UC-05: one forecast per month is saved, with the model that made it. A newer one replaces it.
        var bill = await bills.GetProjectionForUpdateAsync(meter.MeterId, month, ct);
        if (bill is null)
        {
            bill = new BillEstimate { MeterId = meter.MeterId, PeriodStart = month, PeriodEnd = month.EndOfMonth(), IsProjection = true };
            await bills.AddAsync(bill, ct);
        }
        predicted.CopyTo(bill, tariff);
        bill.KwhLower = low.TotalKwh;
        bill.KwhUpper = high.TotalKwh;
        bill.ModelId = version?.ModelId;
        await unitOfWork.SaveChangesAsync(ct);

        return new ForecastResponse(
            asOf, month, month.EndOfMonth(), used,
            predicted.ToForecastPoint(), low.ToForecastPoint(), high.ToForecastPoint(),
            version is null ? ForecastMethods.DailyAverage : ForecastMethods.Model,
            version is null ? null : new ForecastModelInfo(version.ModelId, version.Name),
            BillTexts.ForecastConfidence, bill.BillId, BillTexts.Disclaimer);
    }

    /// <summary>Both are null when no model is active or its files cannot be used: then the daily average is used.</summary>
    private async Task<(ModelVersion? Version, IForecastModel? Model)> FindActiveModelAsync(CancellationToken ct)
    {
        var version = await models.FirstOrDefaultAsync(m => m.IsActive, ct);
        var model = version is null ? null : modelStore.Find(version.Name);
        return model is null ? default : (version, model);
    }

    private bool IsCovered(IReadOnlyList<Reading> orderedReadings, DateOnly from, DateOnly to) =>
        calculator.IsFullyCovered(orderedReadings, calendar.StartOf(from), calendar.StartOf(to.AddDays(1)));
}
