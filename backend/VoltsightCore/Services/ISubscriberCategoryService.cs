using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>Business operations for <see cref="SubscriberCategory"/>.</summary>
public interface ISubscriberCategoryService : IBaseService<SubscriberCategory>
{
    /// <summary>The category dropdown, with the subsidized category first.</summary>
    Task<IReadOnlyList<CategoryResponse>> ListForLookupAsync(CancellationToken ct = default);
}
