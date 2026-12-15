using VoltSight.Core.DTOs.Tariffs;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts tariffs between entities and DTOs. Tiers, deductions and charges must be loaded.</summary>
public static class TariffMappings
{
    public static TariffListItemResponse ToListItem(this TariffVersion v) =>
        new(v.VersionId, v.Name, v.EffectiveFrom, v.EffectiveTo, v.Status);

    public static TariffVersionResponse ToResponse(this TariffVersion v) => new(
        v.VersionId,
        v.Name,
        v.DecisionRef,
        v.EffectiveFrom,
        v.EffectiveTo,
        v.Status,
        v.Tiers.OrderBy(t => t.CategoryCode).ThenBy(t => t.TierNo).Select(t => new TariffTierDto
        {
            CategoryCode = t.CategoryCode,
            TierNo = t.TierNo,
            LowerKwh = t.LowerKwh,
            UpperKwh = t.UpperKwh,
            RateFils = t.RateFils,
        }).ToList(),
        v.Deductions.OrderBy(d => d.CategoryCode).ThenBy(d => d.MinKwh).Select(d => new TariffDeductionDto
        {
            CategoryCode = d.CategoryCode,
            MinKwh = d.MinKwh,
            MaxKwh = d.MaxKwh,
            AmountJd = d.AmountJd,
        }).ToList(),
        v.OtherCharges.OrderBy(c => c.ChargeId).Select(c => new TariffChargeDto
        {
            Name = c.Name,
            ChargeType = c.ChargeType,
            Value = c.Value,
        }).ToList());

    public static TariffTier ToEntity(this TariffTierDto t) => new()
    {
        CategoryCode = t.CategoryCode,
        TierNo = t.TierNo,
        LowerKwh = Round(t.LowerKwh),
        UpperKwh = t.UpperKwh is { } upper ? Round(upper) : null,
        RateFils = Round(t.RateFils),
    };

    public static SubsidyDeduction ToEntity(this TariffDeductionDto d) => new()
    {
        CategoryCode = d.CategoryCode,
        MinKwh = Round(d.MinKwh),
        MaxKwh = Round(d.MaxKwh),
        AmountJd = Round(d.AmountJd),
    };

    public static OtherCharge ToEntity(this TariffChargeDto c) => new()
    {
        Name = c.Name.Trim(),
        ChargeType = c.ChargeType,
        Value = Round(c.Value),
    };

    /// <summary>The columns have 3 decimals.</summary>
    private static decimal Round(decimal value) => Math.Round(value, 3, MidpointRounding.AwayFromZero);
}
