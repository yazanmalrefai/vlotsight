using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class SubscriberCategoryRepository(VoltSightDbContext db) : Repository<SubscriberCategory>(db), ISubscriberCategoryRepository;
