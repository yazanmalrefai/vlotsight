using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class BillLineRepository(VoltSightDbContext db) : Repository<BillLine>(db), IBillLineRepository;
