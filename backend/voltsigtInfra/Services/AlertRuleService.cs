using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class AlertRuleService(IAlertRuleRepository repository, IUnitOfWork unitOfWork)
    : BaseService<AlertRule>(repository, unitOfWork), IAlertRuleService
{
    protected new IAlertRuleRepository Repository { get; } = repository;
}
