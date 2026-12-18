namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>Last month. Jd is null when it has no bill; IsComplete is false when readings are missing for a part of it.</summary>
public record DashboardLastMonth(string Month, decimal Kwh, decimal? Jd, bool IsComplete);
