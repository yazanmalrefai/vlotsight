using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class ModelVersionRepository(VoltSightDbContext db) : Repository<ModelVersion>(db), IModelVersionRepository
{
    public Task LockForChangeAsync(CancellationToken ct = default) =>
        Db.Database.ExecuteSqlAsync($"LOCK TABLE public.model_version IN SHARE ROW EXCLUSIVE MODE", ct);
}
