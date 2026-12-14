namespace VoltSight.Core.Repositories.Base;

/// <summary>Commits the changes staged by all repositories in the current request.</summary>
public interface IUnitOfWork
{
    Task<int> SaveChangesAsync(CancellationToken ct = default);

    /// <summary>Runs <paramref name="work"/> in one database transaction; rolls back if it throws.</summary>
    Task ExecuteInTransactionAsync(Func<CancellationToken, Task> work, CancellationToken ct = default);
}
