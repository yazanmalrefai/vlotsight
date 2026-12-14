namespace VoltSight.Core.Entities;

public class SubsidyDeduction
{
    public long DeductionId { get; set; }
    public long VersionId { get; set; }
    public string CategoryCode { get; set; } = null!;
    public decimal MinKwh { get; set; }
    public decimal MaxKwh { get; set; }
    public decimal AmountJd { get; set; }

    public TariffVersion Version { get; set; } = null!;
}
