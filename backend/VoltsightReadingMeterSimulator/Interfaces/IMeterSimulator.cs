namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>Plays all registered meters: makes their readings and sends them.</summary>
public interface IMeterSimulator
{
    /// <summary>Sends one reading for every registered meter. Returns false when something could not be sent.</summary>
    Task<bool> RunOnceAsync(CancellationToken ct = default);

    /// <summary>FR-10: the meter was replaced; the new one starts at <paramref name="newKwh"/>.</summary>
    Task<bool> ReplaceAsync(long meterId, decimal newKwh, CancellationToken ct = default);
}
