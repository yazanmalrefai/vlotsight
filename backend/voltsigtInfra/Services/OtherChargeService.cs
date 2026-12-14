using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class OtherChargeService(IOtherChargeRepository repository, IUnitOfWork unitOfWork)
    : BaseService<OtherCharge>(repository, unitOfWork), IOtherChargeService
{
    protected new IOtherChargeRepository Repository { get; } = repository;
}
