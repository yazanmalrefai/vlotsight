using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class ApplianceService(IApplianceRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Appliance>(repository, unitOfWork), IApplianceService
{
    protected new IApplianceRepository Repository { get; } = repository;
}
