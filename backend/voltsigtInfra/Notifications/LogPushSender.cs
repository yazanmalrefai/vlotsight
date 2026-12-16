using Microsoft.Extensions.Logging;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Notifications;

/// <summary>Used while Firebase is not configured: writes the push to the console log. Nothing reaches a phone.</summary>
public class LogPushSender(ILogger<LogPushSender> logger) : IPushSender
{
    public Task<PushResult> SendAsync(PushMessage message, CancellationToken ct = default)
    {
        logger.LogInformation("PUSH to {Count} phone(s) | {Title}\n{Body}", message.DeviceTokens.Count, message.Title, message.Body);
        return Task.FromResult(new PushResult(0, []));
    }
}
