namespace VoltSight.Core.Entities;

/// <summary>A tariff version. EffectiveFrom is inclusive, EffectiveTo exclusive; null means open-ended.</summary>
public class TariffVersion
{
    public long VersionId { get; set; }
    public string Name { get; set; } = null!;
    public string? DecisionRef { get; set; }
    public DateOnly EffectiveFrom { get; set; }
    public DateOnly? EffectiveTo { get; set; }
    public string Status { get; set; } = Constants.TariffStatuses.Draft;

    public ICollection<TariffTier> Tiers { get; set; } = new List<TariffTier>();
    public ICollection<SubsidyDeduction> Deductions { get; set; } = new List<SubsidyDeduction>();
    public ICollection<OtherCharge> OtherCharges { get; set; } = new List<OtherCharge>();
}
