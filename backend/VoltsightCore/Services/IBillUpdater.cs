namespace VoltSight.Core.Services;

/// <summary>
/// Keeps the saved bills correct: one bill per meter and month with consumption.
/// Call it inside the transaction that made the change, after saving the change.
/// </summary>
public interface IBillUpdater
{
    /// <summary>After a change to the meter's readings or category.</summary>
    Task UpdateMeterAsync(long meterId, CancellationToken ct = default);

    /// <summary>After a new tariff: the bills of all meters from that month on. Earlier bills are not touched.</summary>
    Task UpdateAllFromAsync(DateOnly month, CancellationToken ct = default);
}
