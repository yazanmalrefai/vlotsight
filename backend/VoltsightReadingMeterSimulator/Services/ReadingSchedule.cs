namespace VoltSight.MeterSimulator.Services;

/// <summary>
/// Readings are made at fixed times: with 60 minutes at 10:00, 11:00, 12:00…; with 15 minutes also at :15, :30 and :45.
/// Fixed times make the history easy to read and the same for every meter.
/// </summary>
public static class ReadingSchedule
{
    /// <summary>The fixed time at or before <paramref name="time"/>.</summary>
    public static DateTimeOffset Floor(DateTimeOffset time, int intervalMinutes)
    {
        var seconds = intervalMinutes * 60L;
        return DateTimeOffset.FromUnixTimeSeconds(time.ToUnixTimeSeconds() / seconds * seconds);
    }

    /// <summary>The first fixed time after <paramref name="time"/>.</summary>
    public static DateTimeOffset Next(DateTimeOffset time, int intervalMinutes) =>
        Floor(time, intervalMinutes).AddMinutes(intervalMinutes);
}
