using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class SubsidyDeductionService(ISubsidyDeductionRepository repository, IUnitOfWork unitOfWork)
    : BaseService<SubsidyDeduction>(repository, unitOfWork), ISubsidyDeductionService
{
    protected new ISubsidyDeductionRepository Repository { get; } = repository;
}
