using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-22: the notification list of the app, and the push to the user's phones.</summary>
public interface INotificationService : IBaseService<Notification>
{
    Task<PagedResponse<NotificationResponse>> ListAsync(long userId, NotificationListQuery query, CancellationToken ct = default);

    Task<UnreadCountResponse> CountUnreadAsync(long userId, CancellationToken ct = default);

    Task MarkReadAsync(long userId, long notificationId, CancellationToken ct = default);

    Task MarkAllReadAsync(long userId, CancellationToken ct = default);

    /// <summary>UC-08, step 3: sends the notification to the user's phones. Does nothing when there are none.</summary>
    Task PushAsync(long notificationId, CancellationToken ct = default);
}
