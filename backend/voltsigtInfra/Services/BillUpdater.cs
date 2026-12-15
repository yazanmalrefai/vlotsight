using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Entities;
using VoltSight.Core.Extensions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>UC-04, step 4: saves the bill of every month that has consumption.</summary>
public class BillUpdater(
    IBillEstimateRepository bills,
    IDailyConsumptionRepository consumption,
    ITariffVersionRepository tariffs,
    ISubscriberCategoryRepository categories,
    IBillCalculator calculator,
    IUnitOfWork unitOfWork) : IBillUpdater
{
    public Task UpdateMeterAsync(long meterId, CancellationToken ct = default) => UpdateAsync(meterId, null, ct);

    public Task UpdateAllFromAsync(DateOnly month, CancellationToken ct = default) => UpdateAsync(null, month, ct);

    private async Task UpdateAsync(long? meterId, DateOnly? from, CancellationToken ct)
    {
        await tariffs.LockForBillsAsync(ct);

        var published = await tariffs.ListPublishedAsync(ct);
        var categoryByCode = (await categories.ListAllAsync(ct)).ToDictionary(c => c.CategoryCode);
        var usage = await consumption.ListMonthlyUsageAsync(meterId, from, ct);
        var saved = (await bills.ListActualForUpdateAsync(meterId, from, ct)).ToDictionary(b => (b.MeterId, b.PeriodStart));

        foreach (var month in usage)
        {
            // The tariff of the month decides, so a new tariff does not change older bills.
            var tariff = published.FirstOrDefault(v =>
                v.EffectiveFrom <= month.Month && (v.EffectiveTo is null || v.EffectiveTo > month.Month));
            if (tariff is null)
                continue;

            if (!saved.Remove((month.MeterId, month.Month), out var bill))
            {
                bill = new BillEstimate { MeterId = month.MeterId, PeriodStart = month.Month, PeriodEnd = month.Month.EndOfMonth() };
                await bills.AddAsync(bill, ct);
            }
            Apply(bill, tariff, calculator.Calculate(tariff, categoryByCode[month.CategoryCode], month.Kwh));
        }

        // What is left has no consumption any more, e.g. after a reading was deleted.
        foreach (var bill in saved.Values)
            bills.Remove(bill);

        await unitOfWork.SaveChangesAsync(ct);
    }

    /// <summary>Copies the result to the bill. Values that did not change are not written again.</summary>
    private static void Apply(BillEstimate bill, TariffVersion tariff, BillCalculation result)
    {
        bill.VersionId = tariff.VersionId;
        bill.TotalKwh = result.TotalKwh;
        bill.DeductionJd = result.DeductionJd;
        bill.TotalJd = result.TotalJd;

        var existing = bill.Lines.ToDictionary(l => l.LineNo);
        foreach (var line in result.Lines)
        {
            if (!existing.Remove(line.LineNo, out var target))
            {
                target = new BillLine { LineNo = line.LineNo };
                bill.Lines.Add(target);
            }
            target.TierNo = line.TierNo;
            target.Kwh = line.Kwh;
            target.RateFils = line.RateFils;
            target.AmountJd = line.AmountJd;
        }
        foreach (var line in existing.Values)
            bill.Lines.Remove(line);
    }
}
