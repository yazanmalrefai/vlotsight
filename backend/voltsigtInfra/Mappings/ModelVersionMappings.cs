using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts model versions to response DTOs.</summary>
public static class ModelVersionMappings
{
    public static ModelVersionResponse ToResponse(this ModelVersion m) =>
        new(m.ModelId, m.Name, m.Algorithm, m.TrainingDataset, m.TrainedAt, m.MaeJd, m.IsActive);
}
