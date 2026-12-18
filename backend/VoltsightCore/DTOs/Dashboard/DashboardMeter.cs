namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>The meter the home screen shows.</summary>
public record DashboardMeter(long MeterId, string? Nickname, string CategoryCode);
