namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>How much electricity a home uses.</summary>
public interface IUsageModel
{
    /// <summary>The kWh used between two moments by a home with this profile (LOW, TYPICAL or HIGH), not rounded.</summary>
    decimal KwhBetween(string profile, DateTimeOffset from, DateTimeOffset to);
}
