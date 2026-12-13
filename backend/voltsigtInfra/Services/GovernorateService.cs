using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class GovernorateService(IGovernorateRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Governorate>(repository, unitOfWork), IGovernorateService
{
    protected new IGovernorateRepository Repository { get; } = repository;
}
