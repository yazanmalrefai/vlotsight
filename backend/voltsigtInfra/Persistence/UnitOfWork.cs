using VoltSight.Core.Repositories.Base;
using VoltSight.Infrastructure.Data;

namespace VoltSight.Infrastructure.Persistence;

/// <summary>
/// Shares the request's DbContext with every repository (all are Scoped),
/// so one SaveChangesAsync commits everything they staged.
/// </summary>
public class UnitOfWork(VoltSightDbContext db) : IUnitOfWork
{
    public Task<int> SaveChangesAsync(CancellationToken ct = default) => db.SaveChangesAsync(ct);

    public async Task ExecuteInTransactionAsync(Func<CancellationToken, Task> work, CancellationToken ct = default)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        await work(ct);
        await db.SaveChangesAsync(ct);
        await transaction.CommitAsync(ct);
    }
}
