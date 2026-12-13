using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class ReadingService(IReadingRepository repository, IUnitOfWork unitOfWork)
    : BaseService<Reading>(repository, unitOfWork), IReadingService
{
    protected new IReadingRepository Repository { get; } = repository;
}
