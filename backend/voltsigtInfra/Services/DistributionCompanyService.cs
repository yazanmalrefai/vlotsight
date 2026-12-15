using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class DistributionCompanyService(IDistributionCompanyRepository repository, IUnitOfWork unitOfWork)
    : BaseService<DistributionCompany>(repository, unitOfWork), IDistributionCompanyService
{
    protected new IDistributionCompanyRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<CompanyResponse>> ListForLookupAsync(CancellationToken ct = default) =>
        (await Repository.ListAllAsync(ct))
            .OrderBy(x => x.CompanyId)
            .Select(x => x.ToResponse())
            .ToList();
}
