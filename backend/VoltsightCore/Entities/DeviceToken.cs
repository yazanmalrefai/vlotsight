namespace VoltSight.Core.Entities;

/// <summary>A phone of a user that receives push notifications. One phone belongs to one user at a time.</summary>
public class DeviceToken
{
    public long DeviceId { get; set; }
    public long UserId { get; set; }
    public string FcmToken { get; set; } = null!;
    public string Platform { get; set; } = null!;
    public DateTimeOffset UpdatedAt { get; set; }

    public AppUser User { get; set; } = null!;
}
