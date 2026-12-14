using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class DailyConsumptionService(IDailyConsumptionRepository repository, IUnitOfWork unitOfWork)
    : BaseService<DailyConsumption>(repository, unitOfWork), IDailyConsumptionService
{
    protected new IDailyConsumptionRepository Repository { get; } = repository;
}
