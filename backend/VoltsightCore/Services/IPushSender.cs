using VoltSight.Core.DTOs.Notifications;

namespace VoltSight.Core.Services;

/// <summary>Sends push notifications to phones. The development version only writes to the log.</summary>
public interface IPushSender
{
    Task<PushResult> SendAsync(PushMessage message, CancellationToken ct = default);
}
