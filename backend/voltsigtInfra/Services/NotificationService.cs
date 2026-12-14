using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class NotificationService(INotificationRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Notification>(repository, unitOfWork), INotificationService
{
    protected new INotificationRepository Repository { get; } = repository;
}
