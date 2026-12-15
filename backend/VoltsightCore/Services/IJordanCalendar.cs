namespace VoltSight.Core.Services;

/// <summary>Days and months as they are in Jordan, whatever the time zone of the server or phone.</summary>
public interface IJordanCalendar
{
    /// <summary>The current moment, in UTC.</summary>
    DateTimeOffset Now { get; }
    DateOnly Today { get; }

    /// <summary>The Jordanian day on which this moment falls.</summary>
    DateOnly DayOf(DateTimeOffset moment);

    /// <summary>The moment this time of day happens in Jordan, in UTC.</summary>
    DateTimeOffset At(DateOnly day, TimeOnly time);

    /// <summary>The moment this day starts in Jordan (midnight), in UTC.</summary>
    DateTimeOffset StartOf(DateOnly day);
}
