using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class GovernorateService(IGovernorateRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Governorate>(repository, unitOfWork), IGovernorateService
{
    protected new IGovernorateRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<GovernorateResponse>> ListForLookupAsync(CancellationToken ct = default) =>
        (await Repository.ListAllAsync(ct))
            .OrderBy(x => x.NameEn, StringComparer.Ordinal)
            .Select(x => x.ToResponse())
            .ToList();
}
