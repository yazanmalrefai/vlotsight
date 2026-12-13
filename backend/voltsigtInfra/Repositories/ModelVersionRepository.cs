using VoltSight.Core.Entities;
using VoltSight.Core.Repositories;
using VoltSight.Infrastructure.Data;
using VoltSight.Infrastructure.Repositories.Base;

namespace VoltSight.Infrastructure.Repositories;

public class ModelVersionRepository(VoltSightDbContext db) : Repository<ModelVersion>(db), IModelVersionRepository;
