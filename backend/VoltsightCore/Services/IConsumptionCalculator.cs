using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>
/// FR-12: turns cumulative readings into consumption. Pure calculation, no database.
/// The readings must belong to one meter and be ordered by time.
/// </summary>
public interface IConsumptionCalculator
{
    /// <summary>
    /// Consumption of each day. The difference between two readings is spread evenly over the time between them,
    /// so days without a reading get a value too (IsInterpolated = true).
    /// Nothing is counted between an old meter's last reading and its replacement's first one: it is unknown.
    /// </summary>
    IReadOnlyList<DailyConsumption> CalculateDaily(IReadOnlyList<Reading> readings);

    /// <summary>True when consumption is known for the whole period: readings on both sides and no meter replacement inside.</summary>
    bool IsFullyCovered(IReadOnlyList<Reading> readings, DateTimeOffset start, DateTimeOffset end);
}
