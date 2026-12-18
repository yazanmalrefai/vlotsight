namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>Use of today until the last reading. Kwh is null when there is no data for today yet.</summary>
public record DashboardDay(DateOnly Day, decimal? Kwh);
