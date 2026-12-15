using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Notifications;

/// <summary>Runs as long as the API and sends the waiting notifications one after the other.</summary>
public class PushWorker(IPushQueue queue, IServiceScopeFactory scopes, ILogger<PushWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var notificationId in queue.ReadAllAsync(stoppingToken))
        {
            try
            {
                // There is no request here, so the worker creates the scope for the DbContext itself.
                await using var scope = scopes.CreateAsyncScope();
                await scope.ServiceProvider.GetRequiredService<INotificationService>().PushAsync(notificationId, stoppingToken);
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                // UC-08: the alert stays in the app's list, and the next notification must still be sent.
                logger.LogError(e, "Notification {NotificationId} could not be pushed.", notificationId);
            }
        }
    }
}
