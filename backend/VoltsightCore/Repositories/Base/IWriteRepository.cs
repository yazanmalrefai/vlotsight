namespace VoltSight.Core.Repositories.Base;

/// <summary>
/// Write operations shared by every entity. They only stage changes;
/// nothing reaches the database until <see cref="IUnitOfWork.SaveChangesAsync"/>.
/// </summary>
public interface IWriteRepository<T> where T : class
{
    Task AddAsync(T entity, CancellationToken ct = default);
    Task AddRangeAsync(IEnumerable<T> entities, CancellationToken ct = default);
    void Update(T entity);
    void Remove(T entity);
}
