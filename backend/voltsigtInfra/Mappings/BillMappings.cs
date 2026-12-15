using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Bills;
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
}
