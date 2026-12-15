namespace VoltSight.Core.Services;

/// <summary>Finds the files of a model version.</summary>
public interface IForecastModelStore
{
    /// <summary>The model, or null when its files are missing or cannot be used. The reason is written to the log.</summary>
    IForecastModel? Find(string name);
}
