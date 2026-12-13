using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class MeterService(IMeterRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Meter>(repository, unitOfWork), IMeterService
{
    protected new IMeterRepository Repository { get; } = repository;
}
