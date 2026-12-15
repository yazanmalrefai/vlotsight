using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-26: registers model versions and sets the active one.</summary>
public class ModelVersionService(IModelVersionRepository repository, IForecastModelStore store, IUnitOfWork unitOfWork)
    : BaseService<ModelVersion>(repository, unitOfWork), IModelVersionService
{
    protected new IModelVersionRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<ModelVersionResponse>> ListAsync(CancellationToken ct = default) =>
        (await Repository.ListAllAsync(ct)).OrderByDescending(m => m.ModelId).Select(m => m.ToResponse()).ToList();

    public async Task<ModelVersionResponse> AddAsync(ModelVersionRequest request, CancellationToken ct = default)
    {
        var version = new ModelVersion
        {
            Name = request.Name,
            Algorithm = request.Algorithm.Trim(),
            TrainingDataset = string.IsNullOrWhiteSpace(request.TrainingDataset) ? null : request.TrainingDataset.Trim(),
            TrainedAt = request.TrainedAt?.ToUniversalTime(),
            MaeJd = request.MaeJd is { } mae ? Math.Round(mae, 3, MidpointRounding.AwayFromZero) : null,
        };

        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            await Repository.LockForChangeAsync(token);
            // The name is also a folder, and Windows does not distinguish upper and lower case there.
            if (await Repository.AnyAsync(m => m.Name.ToLower() == version.Name.ToLower(), token))
                throw new ConflictException("A model version with this name already exists.", ErrorCodes.ModelNameTaken);
            await Repository.AddAsync(version, token);
        }, ct);
        return version.ToResponse();
    }

    public async Task<ModelVersionResponse> ActivateAsync(long modelId, CancellationToken ct = default)
    {
        ModelVersion version = null!;
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            await Repository.LockForChangeAsync(token);
            version = await Repository.GetByIdAsync([modelId], token)
                ?? throw new NotFoundException("The model version was not found.", ErrorCodes.ModelNotFound);
            if (store.Find(version.Name) is null)
                throw new ConflictException(
                    $"The files of '{version.Name}' are missing on the server or cannot be used.", ErrorCodes.ModelFilesInvalid);

            // Switch the old one off first: the database allows only one active version.
            if (await Repository.FirstOrDefaultAsync(m => m.IsActive && m.ModelId != modelId, token) is { } previous)
            {
                previous.IsActive = false;
                await UnitOfWork.SaveChangesAsync(token);
            }
            version.IsActive = true;
        }, ct);
        return version.ToResponse();
    }
}
