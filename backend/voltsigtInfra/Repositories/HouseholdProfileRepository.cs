using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class HouseholdProfileRepository(VoltSightDbContext db) : Repository<HouseholdProfile>(db), IHouseholdProfileRepository;
