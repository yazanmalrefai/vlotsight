namespace VoltSight.Core.Entities;

public class BillEstimate
{
    public long BillId { get; set; }
    public long MeterId { get; set; }
    public long VersionId { get; set; }
    public long? ModelId { get; set; }
    public DateOnly PeriodStart { get; set; }
    public DateOnly PeriodEnd { get; set; }
    public decimal TotalKwh { get; set; }
    public decimal? KwhLower { get; set; }
    public decimal? KwhUpper { get; set; }
    public decimal DeductionJd { get; set; }
    public decimal TotalJd { get; set; }
    public bool IsProjection { get; set; }

    public Meter Meter { get; set; } = null!;
    public TariffVersion Version { get; set; } = null!;
    public ModelVersion? Model { get; set; }
    public ICollection<BillLine> Lines { get; set; } = new List<BillLine>();
}
