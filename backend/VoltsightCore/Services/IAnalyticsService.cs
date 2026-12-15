using VoltSight.Core.DTOs.Analytics;

namespace VoltSight.Core.Services;

/// <summary>FR-17 and FR-18: charts and comparisons of the user's meters.</summary>
public interface IAnalyticsService
{
    /// <summary>FR-17: consumption per day, month or year.</summary>
    Task<ChartResponse> GetChartAsync(long userId, long meterId, ChartQuery query, CancellationToken ct = default);

    /// <summary>FR-18: two periods side by side.</summary>
    Task<ComparisonResponse> CompareAsync(long userId, long meterId, ComparisonQuery query, CancellationToken ct = default);
}
