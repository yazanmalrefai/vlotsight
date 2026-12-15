using VoltSight.Core.DTOs.Forecasts;

namespace VoltSight.Core.Services;

/// <summary>FR-19 and UC-05: the forecast of the user's meters.</summary>
public interface IForecastService
{
    /// <summary>The expected bill at the end of this month. It is also saved, one per meter and month.</summary>
    Task<ForecastResponse> GetAsync(long userId, long meterId, CancellationToken ct = default);
}
