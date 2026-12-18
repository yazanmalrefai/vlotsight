using VoltSight.Core.Entities;
using VoltSight.Core.Repositories.Base;

namespace VoltSight.Core.Repositories;

/// <summary>Data access for <see cref="Appliance"/>.</summary>
public interface IApplianceRepository : IRepository<Appliance>
{
    /// <summary>The appliances of a meter with their reference model, oldest first.</summary>
    Task<IReadOnlyList<Appliance>> ListByMeterAsync(long meterId, CancellationToken ct = default);

    /// <summary>The appliance with its reference model, tracked, or null if it does not exist or its meter belongs to someone else.</summary>
    Task<Appliance?> GetByUserAsync(long userId, long applianceId, CancellationToken ct = default);
}
