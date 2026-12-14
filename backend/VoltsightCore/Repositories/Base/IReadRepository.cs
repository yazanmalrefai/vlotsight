using System.Linq.Expressions;

namespace VoltSight.Core.Repositories.Base;

/// <summary>Read-only data access shared by every entity.</summary>
public interface IReadRepository<T> where T : class
{
    /// <summary>Finds an entity by its primary key (pass each part for a composite key).</summary>
    Task<T?> GetByIdAsync(object[] keyValues, CancellationToken ct = default);
    Task<IReadOnlyList<T>> ListAllAsync(CancellationToken ct = default);
    Task<IReadOnlyList<T>> ListAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default);
    Task<T?> FirstOrDefaultAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default);
    Task<bool> AnyAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default);
    Task<int> CountAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default);
}
