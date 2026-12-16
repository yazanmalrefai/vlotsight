namespace VoltSight.Core.DTOs.Notifications;

/// <summary>
/// FR-22: one notification of the app's list. Title and Body are in the user's language.
/// SentAt is null when no push was delivered to a phone.
/// </summary>
public record NotificationResponse(
    long NotificationId,
    long AlertId,
    long MeterId,
    string? MeterNickname,
    string AlertType,
    string Title,
    string Body,
    DateTimeOffset? SentAt,
    bool IsRead,
    DateTimeOffset CreatedAt);
