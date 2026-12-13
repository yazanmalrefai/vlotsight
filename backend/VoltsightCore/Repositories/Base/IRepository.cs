namespace VoltSight.Core.Repositories.Base;

/// <summary>Read + write operations. Every entity repository interface extends this.</summary>
public interface IRepository<T> : IReadRepository<T>, IWriteRepository<T> where T : class;
