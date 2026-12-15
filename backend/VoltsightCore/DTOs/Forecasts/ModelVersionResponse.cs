namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>FR-26: a registered model version. Only one is active.</summary>
public record ModelVersionResponse(
    long ModelId,
    string Name,
    string Algorithm,
    string? TrainingDataset,
    DateTimeOffset? TrainedAt,
    decimal? MaeJd,
    bool IsActive);
