using VoltSight.Core.DTOs.Forecasts;

namespace VoltSight.Core.Services;

/// <summary>A loaded forecast model.</summary>
public interface IForecastModel
{
    DailyRates Predict(ForecastFeatures features);
}
