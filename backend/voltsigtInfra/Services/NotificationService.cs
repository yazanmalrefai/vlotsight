using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-22: the notification list, and the push to the phones.</summary>
public class NotificationService(
    INotificationRepository repository,
    IDeviceTokenRepository devices,
    IPushSender pushSender,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<Notification>(repository, unitOfWork), INotificationService
{
    protected new INotificationRepository Repository { get; } = repository;

    public async Task<PagedResponse<NotificationResponse>> ListAsync(long userId, NotificationListQuery query, CancellationToken ct = default)
    {
        var (items, total) = await Repository.GetPageAsync(userId, query.UnreadOnly, query.Page, query.PageSize, ct);
        return new PagedResponse<NotificationResponse>(items.Select(ToResponse).ToList(), query.Page, query.PageSize, total);
    }

    public async Task<UnreadCountResponse> CountUnreadAsync(long userId, CancellationToken ct = default) =>
        new(await Repository.CountAsync(n => n.UserId == userId && !n.IsRead, ct));

    public async Task MarkReadAsync(long userId, long notificationId, CancellationToken ct = default)
    {
        if (!await Repository.MarkReadAsync(userId, notificationId, ct))
            throw new NotFoundException("The notification was not found.", ErrorCodes.NotificationNotFound);
    }

    public Task MarkAllReadAsync(long userId, CancellationToken ct = default) => Repository.MarkAllReadAsync(userId, ct);

    public async Task PushAsync(long notificationId, CancellationToken ct = default)
    {
        // It may be gone already, e.g. when the reading or the account was deleted.
        var notification = await Repository.GetWithDetailsAsync(notificationId, ct);
        if (notification is null || !notification.User.IsActive)
            return;

        var tokens = (await devices.ListByUserAsync(notification.UserId, ct)).Select(d => d.FcmToken).ToList();
        if (tokens.Count == 0)
            return;

        var content = ToResponse(notification);
        var result = await pushSender.SendAsync(new PushMessage(tokens, content.Title, content.Body, new Dictionary<string, string>
        {
            ["type"] = "ALERT",
            ["notificationId"] = $"{content.NotificationId}",
            ["alertId"] = $"{content.AlertId}",
            ["meterId"] = $"{content.MeterId}",
            ["alertType"] = content.AlertType,
        }), ct);

        if (result.Delivered > 0)
            await Repository.MarkSentAsync(notificationId, calendar.Now, ct);
        if (result.ExpiredTokens.Count > 0)
            await devices.DeleteAsync(notification.UserId, result.ExpiredTokens, ct);
    }

    private NotificationResponse ToResponse(Notification n) => n.ToResponse(calendar.DayOf(n.Alert.TriggeredAt));
}
