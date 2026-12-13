namespace VoltSight.Core.Entities;

public class Notification
{
    public long NotificationId { get; set; }
    public long UserId { get; set; }
    public long AlertId { get; set; }
    public string Title { get; set; } = null!;
    public DateTimeOffset? SentAt { get; set; }
    public bool IsRead { get; set; }

    public AppUser User { get; set; } = null!;
    public Alert Alert { get; set; } = null!;
}
