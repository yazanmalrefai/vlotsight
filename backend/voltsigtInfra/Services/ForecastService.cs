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
    IBillEstimateRepository bills,
    IMeterForecaster forecaster,
    IBillCalculator billCalculator,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork) : IForecastService
{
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
        var days = await consumption.ListPeriodAsync(meter.MeterId, forecaster.FirstDayNeeded(month), month.EndOfMonth(), ct);

        var result = await forecaster.ForecastAsync(month, allReadings, days, ct);
        if (result.Month is not { } forecast)
            throw new NotEnoughDataException(
                $"A forecast needs {MeterForecaster.MinDays} complete days with readings this month; there are {result.CompleteDays}.",
                ErrorCodes.NotEnoughData);

        var tariff = await tariffs.GetInForceAsync(month, ct)
            ?? throw new ConflictException("No electricity tariff is in force this month.", ErrorCodes.NoActiveTariff);
        // The foreign key of the meter guarantees that the category exists.
        var category = (await categories.GetByIdAsync([meter.CategoryCode], ct))!;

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
        bill.ModelId = result.Model?.ModelId;
        await unitOfWork.SaveChangesAsync(ct);

        return new ForecastResponse(
            result.AsOf, month, month.EndOfMonth(), used,
            predicted.ToForecastPoint(), low.ToForecastPoint(), high.ToForecastPoint(),
            result.Model is null ? ForecastMethods.DailyAverage : ForecastMethods.Model,
            result.Model is { } model ? new ForecastModelInfo(model.ModelId, model.Name) : null,
            BillTexts.ForecastConfidence, bill.BillId, BillTexts.Disclaimer);
    }
}
