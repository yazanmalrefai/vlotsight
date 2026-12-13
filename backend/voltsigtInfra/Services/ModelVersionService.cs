using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class ModelVersionService(IModelVersionRepository repository, IUnitOfWork unitOfWork)
    : BaseService<ModelVersion>(repository, unitOfWork), IModelVersionService
{
    protected new IModelVersionRepository Repository { get; } = repository;
}
