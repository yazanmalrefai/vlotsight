namespace VoltSight.Core.Entities;

public class SubscriberCategory
{
    public string CategoryCode { get; set; } = null!;
    public string NameEn { get; set; } = null!;
    public string NameAr { get; set; } = null!;
    public bool HasFixedDeduction { get; set; }
    public bool ApplyCeiling { get; set; }
}
