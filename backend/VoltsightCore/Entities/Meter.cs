namespace VoltSight.Core.Entities;

public class Meter
{
    public long MeterId { get; set; }
    public long UserId { get; set; }
    public long CompanyId { get; set; }
    public string CategoryCode { get; set; } = null!;
    public string GovCode { get; set; } = null!;
    public string MeterNumber { get; set; } = null!;
    public string? Nickname { get; set; }
    public bool IsSimulated { get; set; }

    public AppUser User { get; set; } = null!;
    public DistributionCompany Company { get; set; } = null!;
    public SubscriberCategory Category { get; set; } = null!;
    public Governorate Governorate { get; set; } = null!;
    public HouseholdProfile? HouseholdProfile { get; set; }
    public MeterDevice? Device { get; set; }
}
