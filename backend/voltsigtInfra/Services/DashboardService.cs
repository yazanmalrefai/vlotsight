using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Dashboard;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Extensions;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// The home screen in one call. It only combines the other services, so every number is the same as on
/// the bill, forecast and consumption screens. A part that cannot be calculated yet is null, not an error.
/// </summary>
public class DashboardService(
    IMeterService meters,
    IDailyConsumptionService consumption,
    IBillEstimateService bills,
    IForecastService forecasts,
    INotificationService notifications,
    IJordanCalendar calendar) : IDashboardService
{
    public async Task<DashboardResponse> GetAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var meter = await meters.GetAsync(userId, meterId, ct);
        var today = calendar.Today;

        var days = await consumption.GetDailyAsync(userId, meterId, new DateRangeQuery { From = today.StartOfMonth(), To = today }, ct);
        var bill = await GetCurrentBillAsync(userId, meterId, ct);
        var monthToDate = new DashboardMonthToDate(bill?.TotalKwh ?? days.Sum(d => d.Kwh), bill?.TotalJd, days.Count);

        return new DashboardResponse(
            new DashboardMeter(meter.MeterId, meter.Nickname, meter.CategoryCode),
            new DashboardDay(today, days.FirstOrDefault(d => d.Day == today)?.Kwh),
            monthToDate,
            bill?.NextTier,
            await GetForecastAsync(userId, meterId, ct),
            await GetLastMonthAsync(userId, meterId, today, ct),
            meter.LastReading?.ReadingAt,
            meter.DeviceStatus,
            (await notifications.CountUnreadAsync(userId, ct)).Count,
            BillTexts.Disclaimer);
    }

    /// <summary>The bill of this month, or null when no tariff is in force.</summary>
    private async Task<BillEstimateResponse?> GetCurrentBillAsync(long userId, long meterId, CancellationToken ct)
    {
        try
        {
            return await bills.GetCurrentAsync(userId, meterId, ct);
        }
        catch (ConflictException e) when (e.Code == ErrorCodes.NoActiveTariff)
        {
            return null;
        }
    }

    /// <summary>The forecast in short, or null when there is not enough data or no tariff.</summary>
    private async Task<DashboardForecast?> GetForecastAsync(long userId, long meterId, CancellationToken ct)
    {
        try
        {
            var f = await forecasts.GetAsync(userId, meterId, ct);
            return new DashboardForecast(f.Predicted.Kwh, f.Predicted.Jd, f.Low.Jd, f.High.Jd, f.Method);
        }
        catch (NotEnoughDataException)
        {
            return null;
        }
        catch (ConflictException e) when (e.Code == ErrorCodes.NoActiveTariff)
        {
            return null;
        }
    }

    /// <summary>Last month's kWh and bill, or null when there is no data for it.</summary>
    private async Task<DashboardLastMonth?> GetLastMonthAsync(long userId, long meterId, DateOnly today, CancellationToken ct)
    {
        var start = today.StartOfMonth().AddMonths(-1);
        var label = $"{start.Year:0000}-{start.Month:00}";
        var month = (await consumption.GetMonthlyAsync(userId, meterId, start.Year, ct)).FirstOrDefault(m => m.Month == label);
        if (month is null)
            return null;

        var bill = (await bills.ListAsync(userId, meterId, start.Year, ct))
            .FirstOrDefault(b => b.PeriodStart == start && !b.IsProjection);
        return new DashboardLastMonth(label, month.Kwh, bill?.TotalJd, month.IsComplete);
    }
}
