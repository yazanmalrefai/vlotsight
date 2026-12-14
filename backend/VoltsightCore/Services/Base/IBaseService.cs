namespace VoltSight.Core.Services.Base;

/// <summary>Shared business operations for every entity. Entity services extend this.</summary>
public interface IBaseService<T> where T : class
{
    /// <summary>Returns the entity or throws NotFoundException.</summary>
    Task<T> GetByIdAsync(object[] keyValues, CancellationToken ct = default);
    Task<IReadOnlyList<T>> GetAllAsync(CancellationToken ct = default);
    Task<T> CreateAsync(T entity, CancellationToken ct = default);
    Task UpdateAsync(T entity, CancellationToken ct = default);
    Task DeleteAsync(object[] keyValues, CancellationToken ct = default);
}
