using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-26: model versions, for administrators.</summary>
public interface IModelVersionService : IBaseService<ModelVersion>
{
    /// <summary>All versions, newest first.</summary>
    Task<IReadOnlyList<ModelVersionResponse>> ListAsync(CancellationToken ct = default);

    /// <summary>Registers a version. It is not active yet.</summary>
    Task<ModelVersionResponse> AddAsync(ModelVersionRequest request, CancellationToken ct = default);

    /// <summary>Makes this version the only active one. Its files must be usable.</summary>
    Task<ModelVersionResponse> ActivateAsync(long modelId, CancellationToken ct = default);
}
