using VoltSight.Core.Entities;

namespace VoltSight.Core.DTOs.Alerts;

/// <summary>A rule that is met: what was measured, and the limit it passed.</summary>
public record AlertFinding(AlertRule Rule, string AlertType, decimal ObservedValue, decimal ExpectedValue);
