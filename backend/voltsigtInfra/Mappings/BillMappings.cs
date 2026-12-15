using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Extensions;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts bills to response DTOs.</summary>
public static class BillMappings
{
    public static BillEstimateResponse ToResponse(
        this BillCalculation c, TariffVersion tariff, string categoryCode, DateOnly month,
        long? billId = null, long? meterId = null, bool isProjection = false) => new(
            billId,
            meterId,
            month.StartOfMonth(),
            month.EndOfMonth(),
            isProjection,
            categoryCode,
            new BillTariff(tariff.VersionId, tariff.Name, tariff.EffectiveFrom),
            c.TotalKwh,
            c.Lines,
            c.EnergyJd,
            c.DeductionJd,
            c.Ceiling,
            c.OtherCharges,
            c.OtherChargesJd,
            c.TotalJd,
            c.NextTier,
            BillTexts.Disclaimer);

    public static BillListItemResponse ToListItem(this BillEstimate b, bool isComplete) =>
        new(b.BillId, b.PeriodStart, b.PeriodEnd, b.TotalKwh, b.TotalJd, b.IsProjection, isComplete);

    /// <summary>Without any use there are no lines: that is the first tier.</summary>
    public static ForecastPoint ToForecastPoint(this BillCalculation c) =>
        new(c.TotalKwh, c.TotalJd, c.Lines.LastOrDefault()?.TierNo ?? 1);

    /// <summary>Copies the result to a bill that will be saved. Values that did not change are not written again.</summary>
    public static void CopyTo(this BillCalculation result, BillEstimate bill, TariffVersion tariff)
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
