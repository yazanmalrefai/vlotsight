namespace VoltSight.Core.Entities;

public class BillLine
{
    public long BillId { get; set; }
    public int LineNo { get; set; }
    public int TierNo { get; set; }
    public decimal Kwh { get; set; }
    public decimal RateFils { get; set; }
    public decimal AmountJd { get; set; }

    public BillEstimate Bill { get; set; } = null!;
}
