using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class ApplianceReferenceService(IApplianceReferenceRepository repository, IUnitOfWork unitOfWork)
    : BaseService<ApplianceReference>(repository, unitOfWork), IApplianceReferenceService
{
    protected new IApplianceReferenceRepository Repository { get; } = repository;
}
