using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Repositories;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

public class WeatherDailyService(IWeatherDailyRepository repository, IUnitOfWork unitOfWork)
    : BaseService<WeatherDaily>(repository, unitOfWork), IWeatherDailyService
{
    protected new IWeatherDailyRepository Repository { get; } = repository;
}
