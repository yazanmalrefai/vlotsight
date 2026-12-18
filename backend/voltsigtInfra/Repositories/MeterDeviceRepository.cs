using Microsoft.EntityFrameworkCore;
using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class MeterDeviceRepository(VoltSightDbContext db) : Repository<MeterDevice>(db), IMeterDeviceRepository
{
    public Task<MeterDevice?> GetByKeyHashAsync(string keyHash, CancellationToken ct = default) =>
        Set.Include(d => d.Meter).FirstOrDefaultAsync(d => d.KeyHash == keyHash, ct);
}
