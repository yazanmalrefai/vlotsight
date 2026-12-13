using System.Linq.Expressions;
using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Repositories.Base;
using VoltSight.Infrastructure.Data;

namespace VoltSight.Infrastructure.Repositories.Base;

/// <summary>EF Core implementation of the shared read/write operations. Entity repositories inherit it.</summary>
public abstract class Repository<T>(VoltSightDbContext db) : IRepository<T> where T : class
{
    protected readonly VoltSightDbContext Db = db;
    protected DbSet<T> Set => Db.Set<T>();

    public async Task<T?> GetByIdAsync(object[] keyValues, CancellationToken ct = default) =>
        await Set.FindAsync(keyValues, ct);

    public async Task<IReadOnlyList<T>> ListAllAsync(CancellationToken ct = default) =>
        await Set.AsNoTracking().ToListAsync(ct);

    public async Task<IReadOnlyList<T>> ListAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default) =>
        await Set.AsNoTracking().Where(predicate).ToListAsync(ct);

    public Task<T?> FirstOrDefaultAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default) =>
        Set.FirstOrDefaultAsync(predicate, ct);

    public Task<bool> AnyAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default) =>
        Set.AnyAsync(predicate, ct);

    public Task<int> CountAsync(Expression<Func<T, bool>> predicate, CancellationToken ct = default) =>
        Set.CountAsync(predicate, ct);

    public async Task AddAsync(T entity, CancellationToken ct = default) => await Set.AddAsync(entity, ct);

    public Task AddRangeAsync(IEnumerable<T> entities, CancellationToken ct = default) => Set.AddRangeAsync(entities, ct);

    public void Update(T entity) => Set.Update(entity);

    public void Remove(T entity) => Set.Remove(entity);
}
