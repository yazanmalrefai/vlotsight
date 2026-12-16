namespace VoltSight.Core.DTOs.Alerts;

/// <summary>
/// One alert of the history. ObservedValue is what was measured and ExpectedValue the limit it passed,
/// in kWh or JD depending on AlertType. Message is in the user's language.
/// </summary>
public record AlertResponse(
    long AlertId,
    long RuleId,
    long MeterId,
    string AlertType,
    decimal ObservedValue,
    decimal? ExpectedValue,
    string Message,
    DateTimeOffset TriggeredAt);
