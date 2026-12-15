using FirebaseAdmin.Messaging;
using Microsoft.Extensions.Logging;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Notifications;

/// <summary>FR-22: sends with Firebase Cloud Messaging, to Android and iOS.</summary>
public class FcmPushSender(FirebaseMessaging messaging, ILogger<FcmPushSender> logger) : IPushSender
{
    public async Task<PushResult> SendAsync(PushMessage message, CancellationToken ct = default)
    {
        var response = await messaging.SendEachForMulticastAsync(new MulticastMessage
        {
#pragma warning disable CS0618 // Firebase prepares a newer kind of id, but the app's Firebase plugin still gives tokens.
            Tokens = message.DeviceTokens,
#pragma warning restore CS0618
            Notification = new Notification { Title = message.Title, Body = message.Body },
            Data = message.Data,
            // Without "high", Android may keep the message until the phone is used again.
            Android = new AndroidConfig { Priority = Priority.High },
        }, ct);

        var expired = new List<string>();
        for (var i = 0; i < response.Responses.Count; i++)
        {
            if (response.Responses[i].Exception is not { } error)
                continue;

            if (error.MessagingErrorCode is MessagingErrorCode.Unregistered or MessagingErrorCode.SenderIdMismatch)
                expired.Add(message.DeviceTokens[i]);
            else
                logger.LogWarning("Firebase refused a push: {Code} {Reason}", error.MessagingErrorCode, error.Message);
        }
        return new PushResult(response.SuccessCount, expired);
    }
}
