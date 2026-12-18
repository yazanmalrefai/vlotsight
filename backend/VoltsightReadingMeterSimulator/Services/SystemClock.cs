using VoltSight.MeterSimulator.Interfaces;

namespace VoltSight.MeterSimulator.Services;

/// <summary>The real clock of the computer.</summary>
public class SystemClock : IClock
{
    /// <summary>Jordan uses UTC+3 all year since 2022; the time zone database is used when the computer has it.</summary>
    private static readonly TimeZoneInfo Jordan = FindJordan();

    public DateTimeOffset UtcNow => DateTimeOffset.FromUnixTimeSeconds(DateTimeOffset.UtcNow.ToUnixTimeSeconds());

    public DateTimeOffset ToJordan(DateTimeOffset time) => TimeZoneInfo.ConvertTime(time, Jordan);

    private static TimeZoneInfo FindJordan()
    {
        try
        {
            return TimeZoneInfo.FindSystemTimeZoneById("Asia/Amman");
        }
        catch (TimeZoneNotFoundException)
        {
            return TimeZoneInfo.CreateCustomTimeZone("Jordan", TimeSpan.FromHours(3), "Jordan", "Jordan");
        }
    }
}
