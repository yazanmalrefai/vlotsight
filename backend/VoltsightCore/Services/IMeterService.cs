using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>
/// FR-06, FR-07 and UC-03: the user's own meters. Every method takes the user id and throws
/// NotFoundException for a meter that belongs to someone else, as if it did not exist.
/// </summary>
public interface IMeterService : IBaseService<Meter>
{
    Task<IReadOnlyList<MeterResponse>> ListAsync(long userId, CancellationToken ct = default);
    Task<MeterResponse> GetAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>FR-07: a second subsidized meter is saved as non-subsidized, and the response says so.</summary>
    Task<MeterCreatedResponse> AddAsync(long userId, CreateMeterRequest request, CancellationToken ct = default);

    /// <summary>FR-07: unlike adding, changing a second meter to subsidized is refused (ConflictException).</summary>
    Task<MeterResponse> EditAsync(long userId, long meterId, UpdateMeterRequest request, CancellationToken ct = default);

    /// <summary>Deletes the meter with its readings, bills, alerts and appliances.</summary>
    Task RemoveAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>The meter entity if this user owns it; used by every feature that works on a meter.</summary>
    Task<Meter> GetOwnedAsync(long userId, long meterId, CancellationToken ct = default);
}
