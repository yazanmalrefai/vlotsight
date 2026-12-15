namespace VoltSight.Core.Extensions;

/// <summary>The first and last day of a month. Bills and consumption are per calendar month.</summary>
public static class DateOnlyExtensions
{
    public static DateOnly StartOfMonth(this DateOnly day) => new(day.Year, day.Month, 1);

    public static DateOnly EndOfMonth(this DateOnly day) => new(day.Year, day.Month, DateTime.DaysInMonth(day.Year, day.Month));
}
