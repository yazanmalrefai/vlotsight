using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class SubscriberCategoryService(ISubscriberCategoryRepository repository, IUnitOfWork unitOfWork)
    : BaseService<SubscriberCategory>(repository, unitOfWork), ISubscriberCategoryService
{
    protected new ISubscriberCategoryRepository Repository { get; } = repository;
}
