using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>
/// UC-08: keeps the alerts of the current month correct when the readings change.
/// Call it inside the transaction that made the change, after the consumption and the bills were updated.
/// </summary>
public interface IAlertChecker
{
    /// <summary>
    /// After new readings: saves an alert and its notification for every rule that is met.
    /// A rule does not repeat the same alert in the same month. Returns the new alerts with their notifications.
    /// </summary>
    Task<IReadOnlyList<Alert>> CheckAsync(Meter meter, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default);

    /// <summary>After a reading was deleted: removes this month's alerts that were caused by use that is gone.</summary>
    Task WithdrawAsync(Meter meter, IReadOnlyList<Reading> orderedReadings, CancellationToken ct = default);
}
