using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class AlertService(IAlertRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Alert>(repository, unitOfWork), IAlertService
{
    protected new IAlertRepository Repository { get; } = repository;
}
