using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class TariffVersionService(ITariffVersionRepository repository, IUnitOfWork unitOfWork)
    : BaseService<TariffVersion>(repository, unitOfWork), ITariffVersionService
{
    protected new ITariffVersionRepository Repository { get; } = repository;
}
