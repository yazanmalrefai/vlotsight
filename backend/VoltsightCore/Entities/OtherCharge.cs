namespace VoltSight.Core.Entities;

/// <summary>An extra charge: FIXED is in JD, PERCENT is a percentage (5 = 5%).</summary>
public class OtherCharge
{
    public long ChargeId { get; set; }
    public long VersionId { get; set; }
    public string Name { get; set; } = null!;
    public string ChargeType { get; set; } = Constants.ChargeTypes.Fixed;
    public decimal Value { get; set; }

    public TariffVersion Version { get; set; } = null!;
}
