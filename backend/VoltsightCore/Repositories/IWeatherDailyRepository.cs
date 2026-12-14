using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="WeatherDaily"/>. Add WeatherDaily-specific queries here.</summary>
public interface IWeatherDailyRepository : IRepository<WeatherDaily>;
