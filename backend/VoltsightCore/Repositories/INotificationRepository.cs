using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Notification"/>. The Mark methods write directly, without SaveChangesAsync.</summary>
public interface INotificationRepository : IRepository<Notification>
{
    /// <summary>One page of the user's notifications with alert, rule, meter and user, newest first, and the total number.</summary>
    Task<(IReadOnlyList<Notification> Items, int TotalCount)> GetPageAsync(
        long userId, bool unreadOnly, int page, int pageSize, CancellationToken ct = default);

    /// <summary>The notification with alert, rule, meter and user.</summary>
    Task<Notification?> GetWithDetailsAsync(long notificationId, CancellationToken ct = default);

    /// <summary>False if the user has no such notification.</summary>
    Task<bool> MarkReadAsync(long userId, long notificationId, CancellationToken ct = default);

    Task MarkAllReadAsync(long userId, CancellationToken ct = default);

    Task MarkSentAsync(long notificationId, DateTimeOffset sentAt, CancellationToken ct = default);
}
