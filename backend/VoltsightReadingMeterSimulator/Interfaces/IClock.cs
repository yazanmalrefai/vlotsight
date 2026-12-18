namespace VoltSight.MeterSimulator.Interfaces;

/// <summary>The current time. An interface, so the time can be fixed in a test.</summary>
public interface IClock
{
    /// <summary>Now in UTC, in whole seconds (the server stores whole seconds).</summary>
    DateTimeOffset UtcNow { get; }

    /// <summary>The same moment in Jordan time, which decides evening, night and weekend.</summary>
    DateTimeOffset ToJordan(DateTimeOffset time);
}
