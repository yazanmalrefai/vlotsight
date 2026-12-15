using System.Collections.Concurrent;
using Microsoft.Extensions.Logging;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Forecasting;

/// <summary>Reads models from ForecastModels/{name} next to the program and keeps them in memory.</summary>
public class ForecastModelStore(ILogger<ForecastModelStore> logger) : IForecastModelStore
{
    private static readonly string Root = Path.Combine(AppContext.BaseDirectory, "ForecastModels");
    private readonly ConcurrentDictionary<string, IForecastModel> _loaded = new();

    public IForecastModel? Find(string name)
    {
        if (_loaded.TryGetValue(name, out var model))
            return model;

        try
        {
            return _loaded[name] = LightGbmForecastModel.Load(Path.Combine(Root, name));
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or FormatException)
        {
            // Not remembered, so the model works as soon as the files are corrected.
            logger.LogError(e, "The forecast model {Name} cannot be used.", name);
            return null;
        }
    }
}
