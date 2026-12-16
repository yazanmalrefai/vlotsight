namespace VoltSight.Core.DTOs.Notifications;

/// <summary>A push notification for all phones of one user. The app reads Data when the user taps it.</summary>
public record PushMessage(IReadOnlyList<string> DeviceTokens, string Title, string Body, IReadOnlyDictionary<string, string> Data);
