using VoltSight.Core.DTOs.Common;

namespace VoltSight.Core.DTOs.Notifications;

/// <summary>Filter and page of the notification list.</summary>
public class NotificationListQuery : PageQuery
{
    public bool UnreadOnly { get; set; }
}
