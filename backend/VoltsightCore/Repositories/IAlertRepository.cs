using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Alert"/>. Add Alert-specific queries here.</summary>
public interface IAlertRepository : IRepository<Alert>;
