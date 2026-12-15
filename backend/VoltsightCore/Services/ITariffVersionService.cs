using VoltSight.Core.DTOs.Tariffs;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-24 and UC-10: tariff versions, for administrators. Only a DRAFT can be changed or deleted.</summary>
public interface ITariffVersionService : IBaseService<TariffVersion>
{
    Task<IReadOnlyList<TariffListItemResponse>> ListAsync(CancellationToken ct = default);

    Task<TariffVersionResponse> GetAsync(long versionId, CancellationToken ct = default);

    /// <summary>UC-10, steps 1 and 2: saves a new draft.</summary>
    Task<TariffVersionResponse> AddAsync(TariffVersionRequest request, CancellationToken ct = default);

    /// <summary>Replaces everything in a draft.</summary>
    Task<TariffVersionResponse> EditAsync(long versionId, TariffVersionRequest request, CancellationToken ct = default);

    Task RemoveAsync(long versionId, CancellationToken ct = default);

    /// <summary>UC-10, step 3: checks the structure and the test cases. Changes nothing.</summary>
    Task<TariffTestResult> TestAsync(long versionId, TariffTestRequest request, CancellationToken ct = default);

    /// <summary>
    /// UC-10, step 4: runs the test and, only if it passes, publishes the draft, ends the previous version
    /// and calculates the bills of the new period again.
    /// </summary>
    Task<TariffVersionResponse> ActivateAsync(long versionId, TariffTestRequest request, CancellationToken ct = default);
}
