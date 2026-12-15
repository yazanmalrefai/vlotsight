using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class SubscriberCategoryService(ISubscriberCategoryRepository repository, IUnitOfWork unitOfWork)
    : BaseService<SubscriberCategory>(repository, unitOfWork), ISubscriberCategoryService
{
    protected new ISubscriberCategoryRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<CategoryResponse>> ListForLookupAsync(CancellationToken ct = default) =>
        (await Repository.ListAllAsync(ct))
            .OrderByDescending(x => x.HasFixedDeduction).ThenBy(x => x.CategoryCode, StringComparer.Ordinal)
            .Select(x => x.ToResponse())
            .ToList();
}
