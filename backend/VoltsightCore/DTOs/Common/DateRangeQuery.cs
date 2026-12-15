namespace VoltSight.Core.DTOs.Common;

/// <summary>Optional period in the address: ?from=2026-12-01&amp;to=2026-12-31. Both days are included.</summary>
public class DateRangeQuery
{
    public DateOnly? From { get; set; }
    public DateOnly? To { get; set; }
}
