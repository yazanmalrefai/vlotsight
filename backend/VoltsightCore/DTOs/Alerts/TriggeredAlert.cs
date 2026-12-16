namespace VoltSight.Core.DTOs.Alerts;

/// <summary>UC-04 and UC-08: an alert caused by the reading that was just saved.</summary>
public record TriggeredAlert(long AlertId, string AlertType, string Message);
