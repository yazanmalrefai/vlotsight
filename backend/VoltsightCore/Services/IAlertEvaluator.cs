using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>Decides which rules are met. Works without a database, so it can be tested alone.</summary>
public interface IAlertEvaluator
{
    /// <summary>Paused rules and unknown types are skipped.</summary>
    IReadOnlyList<AlertFinding> Evaluate(IEnumerable<AlertRule> rules, MonthStatus month);
}
