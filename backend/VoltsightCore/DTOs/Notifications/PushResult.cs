namespace VoltSight.Core.DTOs.Notifications;

/// <param name="Delivered">How many phones accepted the message.</param>
/// <param name="ExpiredTokens">Tokens that no longer work, e.g. because the app was removed.</param>
public record PushResult(int Delivered, IReadOnlyList<string> ExpiredTokens);
