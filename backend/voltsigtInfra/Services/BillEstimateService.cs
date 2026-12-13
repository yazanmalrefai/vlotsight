using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class BillEstimateService(IBillEstimateRepository repository, IUnitOfWork unitOfWork)
    : BaseService<BillEstimate>(repository, unitOfWork), IBillEstimateService
{
    protected new IBillEstimateRepository Repository { get; } = repository;
}
