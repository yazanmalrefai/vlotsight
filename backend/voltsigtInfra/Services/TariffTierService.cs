using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class TariffTierService(ITariffTierRepository repository, IUnitOfWork unitOfWork)
    : BaseService<TariffTier>(repository, unitOfWork), ITariffTierService
{
    protected new ITariffTierRepository Repository { get; } = repository;
}
