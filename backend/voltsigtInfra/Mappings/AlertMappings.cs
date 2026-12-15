using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Entities;
using VoltSight.Infrastructure.Services;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts rules, alerts and notifications to response DTOs.</summary>
public static class AlertMappings
{
    public static AlertRuleResponse ToResponse(this AlertRule r) =>
        new(r.RuleId, r.MeterId, r.RuleType, r.ThresholdValue, r.IsActive);

    /// <summary>For an alert that was just created: its notification has the text in the user's language.</summary>
    public static TriggeredAlert ToTriggered(this Alert a) => new(a.AlertId, a.AlertType, a.Notification!.Title);

    /// <summary>Rule, meter, user and notification must be loaded. The day is the day of the alert in Jordan.</summary>
    public static AlertResponse ToResponse(this Alert a, DateOnly day) => new(
        a.AlertId, a.RuleId, a.Rule.MeterId, a.AlertType, a.ObservedValue, a.ExpectedValue,
        AlertTexts.Find(a, a.Rule.Meter, day, a.Rule.Meter.User.Language)?.Title ?? a.Notification?.Title ?? "",
        a.TriggeredAt);

    /// <summary>Alert, rule, meter and user must be loaded. The day is the day of the alert in Jordan.</summary>
    public static NotificationResponse ToResponse(this Notification n, DateOnly day)
    {
        var meter = n.Alert.Rule.Meter;
        var (title, body) = AlertTexts.Find(n.Alert, meter, day, n.User.Language) ?? (n.Title, "");
        return new NotificationResponse(
            n.NotificationId, n.AlertId, meter.MeterId, meter.Nickname, n.Alert.AlertType,
            title, body, n.SentAt, n.IsRead, n.Alert.TriggeredAt);
    }
}
