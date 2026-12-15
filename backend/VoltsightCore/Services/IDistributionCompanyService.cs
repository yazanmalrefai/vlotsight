using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>Business operations for <see cref="DistributionCompany"/>.</summary>
public interface IDistributionCompanyService : IBaseService<DistributionCompany>
{
    /// <summary>The company dropdown, sorted by id.</summary>
    Task<IReadOnlyList<CompanyResponse>> ListForLookupAsync(CancellationToken ct = default);
}
