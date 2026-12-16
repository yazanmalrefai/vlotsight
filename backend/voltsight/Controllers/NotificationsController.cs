using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-22: my notifications, kept in the app even when push is off.</summary>
[ApiController]
[Route("api/notifications")]
public class NotificationsController(INotificationService notifications, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>My notifications, newest first.</summary>
    [HttpGet]
    [ProducesResponseType<PagedResponse<NotificationResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<PagedResponse<NotificationResponse>>> List([FromQuery] NotificationListQuery query, CancellationToken ct) =>
        Ok(await notifications.ListAsync(currentUser.UserId, query, ct));

    /// <summary>The number for the bell icon.</summary>
    [HttpGet("unread-count")]
    [ProducesResponseType<UnreadCountResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<UnreadCountResponse>> UnreadCount(CancellationToken ct) =>
        Ok(await notifications.CountUnreadAsync(currentUser.UserId, ct));

    /// <summary>Mark one notification as read.</summary>
    [HttpPost("{notificationId:long}/read")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Read(long notificationId, CancellationToken ct)
    {
        await notifications.MarkReadAsync(currentUser.UserId, notificationId, ct);
        return NoContent();
    }

    /// <summary>Mark all my notifications as read.</summary>
    [HttpPost("read-all")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> ReadAll(CancellationToken ct)
    {
        await notifications.MarkAllReadAsync(currentUser.UserId, ct);
        return NoContent();
    }
}
