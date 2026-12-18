using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>Plays one meter: makes its readings and sends them.</summary>
public interface IMeterSimulator
{
    /// <summary>
    /// Makes the readings that are due (one per interval since the last one) and sends all unsent readings.
    /// With <paramref name="readNow"/>, one more reading is made at this moment. Returns false when the meter must stop.
    /// </summary>
    Task<bool> RunOnceAsync(MeterOptions meter, bool readNow, CancellationToken ct = default);

    /// <summary>FR-10: the meter was replaced; the new one starts at <paramref name="newKwh"/>. Sends that reading now.</summary>
    Task<bool> ReplaceAsync(MeterOptions meter, decimal newKwh, CancellationToken ct = default);
}
