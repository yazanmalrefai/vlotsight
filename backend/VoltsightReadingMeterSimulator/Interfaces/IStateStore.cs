using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>The memory of the meters, kept between runs.</summary>
public interface IStateStore
{
    /// <summary>Where the memory is kept, to show it in the console.</summary>
    string Location { get; }

    /// <summary>The memory of a meter; a new, empty one when the meter has none yet.</summary>
    MeterState Get(string meterName);

    /// <summary>Writes the memory of all meters to disk.</summary>
    Task SaveAsync(CancellationToken ct = default);
}
