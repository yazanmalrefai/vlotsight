using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class HouseholdProfileService(IHouseholdProfileRepository repository, IUnitOfWork unitOfWork)
    : BaseService<HouseholdProfile>(repository, unitOfWork), IHouseholdProfileService
{
    protected new IHouseholdProfileRepository Repository { get; } = repository;
}
