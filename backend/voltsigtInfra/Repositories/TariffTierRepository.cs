using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class TariffTierRepository(VoltSightDbContext db) : Repository<TariffTier>(db), ITariffTierRepository;
