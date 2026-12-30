namespace VoltSight.MeterSimulator.Services;

/// <summary>Readings are made at fixed times: with 30 seconds at 10:00:00, 10:00:30, 10:01:00…</summary>
public static class ReadingSchedule
{
    /// <summary>The first fixed time after <paramref name="time"/>.</summary>
    public static DateTimeOffset Next(DateTimeOffset time, int intervalSeconds) =>
        DateTimeOffset.FromUnixTimeSeconds((time.ToUnixTimeSeconds() / intervalSeconds + 1) * intervalSeconds);
}
