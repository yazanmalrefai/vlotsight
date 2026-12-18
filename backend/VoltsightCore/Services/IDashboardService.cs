using VoltSight.Core.DTOs.Dashboard;

namespace VoltSight.Core.Services;

/// <summary>The home screen of a meter: today, this month, the next tier, the forecast and last month.</summary>
public interface IDashboardService
{
    Task<DashboardResponse> GetAsync(long userId, long meterId, CancellationToken ct = default);
}
