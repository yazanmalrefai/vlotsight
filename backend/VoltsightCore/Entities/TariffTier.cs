namespace VoltSight.Core.Entities;

/// <summary>A tariff tier. LowerKwh is exclusive, UpperKwh inclusive; null UpperKwh means unlimited.</summary>
public class TariffTier
{
    public long TierId { get; set; }
    public long VersionId { get; set; }
    public string CategoryCode { get; set; } = null!;
    public int TierNo { get; set; }
    public decimal LowerKwh { get; set; }
    public decimal? UpperKwh { get; set; }
    public decimal RateFils { get; set; }

    public TariffVersion Version { get; set; } = null!;
}
