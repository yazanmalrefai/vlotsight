using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>UC-08: checks the rules of a meter after its readings changed.</summary>
public class AlertChecker(
    IAlertRuleRepository rules,
    IAlertRepository alerts,
    IUserRepository users,
    IDailyConsumptionRepository consumption,
    ITariffVersionRepository tariffs,
    ISubscriberCategoryRepository categories,
    IMeterForecaster forecaster,
    IBillCalculator billCalculator,
    IAlertEvaluator evaluator,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork) : IAlertChecker
{
    /// <summary>
    /// FR-21: the first forecast of the month is compared after a week. Measured on real homes (2024 and 2025):
    /// 10 to 15% of the months get this alert. Comparing with a forecast of 3 days ago would give it in half of them.
    /// </summary>
    private const int DaysBeforeComparing = 7;

    public async Task<IReadOnlyList<Alert>> CheckAsync(Meter meter, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default)
    {
        var meterRules = await rules.ListByMeterAsync(meter.MeterId, ct);
        if (!meterRules.Any(r => r.IsActive))
            return [];

        var findings = evaluator.Evaluate(meterRules, await ReadMonthAsync(meter, orderedReadings, ct));
        if (findings.Count == 0)
            return [];

        var earlier = await ListThisMonthAsync(meter, ct);
        // The foreign key of the meter guarantees that the user exists.
        var language = (await users.GetByIdAsync([meter.UserId], ct))!.Language;

        var added = new List<Alert>();
        foreach (var finding in findings.Where(f => !earlier.Any(a => IsSame(a, f))))
        {
            var alert = new Alert
            {
                RuleId = finding.Rule.RuleId,
                AlertType = finding.AlertType,
                ObservedValue = finding.ObservedValue,
                ExpectedValue = finding.ExpectedValue,
                TriggeredAt = calendar.Now,
            };
            var text = AlertTexts.Find(alert, meter, calendar.Today, language)!.Value;
            alert.Notification = new Notification { UserId = meter.UserId, Title = text.Title };
            await alerts.AddAsync(alert, ct);
            added.Add(alert);
        }
        await unitOfWork.SaveChangesAsync(ct);
        return added;
    }

    public async Task WithdrawAsync(Meter meter, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default)
    {
        var earlier = await ListThisMonthAsync(meter, ct);
        if (earlier.Count == 0)
            return;

        // An alert stays only if the meter still shows at least the use that caused it.
        var month = await ReadMonthAsync(meter, orderedReadings, ct);
        foreach (var alert in earlier)
        {
            var now = alert.AlertType switch
            {
                AlertTypes.KwhLimit or AlertTypes.TierWarning => month.Kwh,
                AlertTypes.AboveForecast => month.CompleteKwh,
                AlertTypes.BudgetJd => month.Bill?.TotalJd ?? 0,
                AlertTypes.BudgetForecast => month.ForecastJd ?? 0,
                _ => alert.ObservedValue,   // not ours: keep it
            };
            if (now < alert.ObservedValue)
                alerts.Remove(alert);       // the database deletes its notification too
        }
        await unitOfWork.SaveChangesAsync(ct);
    }

    private Task<IReadOnlyList<Alert>> ListThisMonthAsync(Meter meter, CancellationToken ct) =>
        alerts.ListSinceAsync(meter.MeterId, calendar.StartOf(calendar.Today.StartOfMonth()), ct);

    /// <summary>
    /// Once a month for each limit: a changed limit, or the next tier, may give a new alert.
    /// The limit of ABOVE_FORECAST moves every day, so there only the type counts.
    /// </summary>
    private static bool IsSame(Alert alert, AlertFinding finding) =>
        alert.RuleId == finding.Rule.RuleId
        && alert.AlertType == finding.AlertType
        && (alert.AlertType == AlertTypes.AboveForecast || alert.ExpectedValue == finding.ExpectedValue);

    private async Task<MonthStatus> ReadMonthAsync(Meter meter, IReadOnlyList<Reading> orderedReadings, CancellationToken ct)
    {
        var month = calendar.Today.StartOfMonth();
        var days = await consumption.ListPeriodAsync(meter.MeterId, forecaster.FirstDayNeeded(month), month.EndOfMonth(), ct);
        var kwh = days.Where(d => d.Day >= month).Sum(d => d.Kwh);

        var tariff = await tariffs.GetInForceAsync(month, ct);
        // The foreign key of the meter guarantees that the category exists.
        var category = (await categories.GetByIdAsync([meter.CategoryCode], ct))!;

        var forecast = await forecaster.ForecastAsync(month, orderedReadings, days, ct);
        var first = await FindFirstForecastAsync(month, orderedReadings, days, ct);
        var canCompare = first is not null && forecast.AsOf.DayNumber - first.AsOf.DayNumber >= DaysBeforeComparing;

        return new MonthStatus(
            kwh,
            tariff is null ? null : billCalculator.Calculate(tariff, category, kwh),
            tariff is null || forecast.Month is null
                ? null
                : billCalculator.Calculate(tariff, category, Math.Max(forecast.Month.PredictedKwh, kwh)).TotalJd,
            forecast.CompleteKwh,
            canCompare ? first!.HighUntil(forecast.AsOf) : null);
    }

    /// <summary>The first forecast the user could see this month, made with only the readings of that moment.</summary>
    private async Task<MeterForecast?> FindFirstForecastAsync(
        DateOnly month, IReadOnlyList<Reading> orderedReadings, IReadOnlyList<DailyConsumption> days, CancellationToken ct)
    {
        var firstPossible = calendar.StartOf(month.AddDays(MeterForecaster.MinDays));
        for (var count = 1; count <= orderedReadings.Count; count++)
        {
            if (orderedReadings[count - 1].ReadingAt < firstPossible)
                continue;

            var forecast = await forecaster.ForecastAsync(month, orderedReadings.Take(count).ToList(), days, ct);
            if (forecast.Month is not null)
                return forecast;
        }
        return null;
    }
}
