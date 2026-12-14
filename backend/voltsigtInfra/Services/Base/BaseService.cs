using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services.Base;

namespace VoltSight.Infrastructure.Services.Base;

/// <summary>
/// Implements the shared operations once on top of IRepository + IUnitOfWork.
/// Override the virtual methods to add entity-specific business rules.
/// </summary>
public abstract class BaseService<T>(IRepository<T> repository, IUnitOfWork unitOfWork) : IBaseService<T>
    where T : class
{
    protected readonly IRepository<T> Repository = repository;
    protected readonly IUnitOfWork UnitOfWork = unitOfWork;

    public virtual async Task<T> GetByIdAsync(object[] keyValues, CancellationToken ct = default) =>
        await Repository.GetByIdAsync(keyValues, ct)
        ?? throw new NotFoundException($"{typeof(T).Name} ({string.Join(", ", keyValues)}) was not found.");

    public virtual Task<IReadOnlyList<T>> GetAllAsync(CancellationToken ct = default) =>
        Repository.ListAllAsync(ct);

    public virtual async Task<T> CreateAsync(T entity, CancellationToken ct = default)
    {
        await Repository.AddAsync(entity, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return entity;
    }

    public virtual async Task UpdateAsync(T entity, CancellationToken ct = default)
    {
        Repository.Update(entity);
        await UnitOfWork.SaveChangesAsync(ct);
    }

    public virtual async Task DeleteAsync(object[] keyValues, CancellationToken ct = default)
    {
        var entity = await GetByIdAsync(keyValues, ct);
        Repository.Remove(entity);
        await UnitOfWork.SaveChangesAsync(ct);
    }
}
