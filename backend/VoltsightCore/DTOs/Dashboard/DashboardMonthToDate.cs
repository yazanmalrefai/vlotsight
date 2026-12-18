namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>This month until the last reading. Jd is null when no tariff is in force. Days counts the days with data.</summary>
public record DashboardMonthToDate(decimal Kwh, decimal? Jd, int Days);
