using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class BillLineService(IBillLineRepository repository, IUnitOfWork unitOfWork)
    : BaseService<BillLine>(repository, unitOfWork), IBillLineService
{
    protected new IBillLineRepository Repository { get; } = repository;
}
