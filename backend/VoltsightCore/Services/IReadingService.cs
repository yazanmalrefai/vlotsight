using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.DeviceReadings;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-09, FR-10, FR-11 and UC-04: the readings of the user's meters.</summary>
public interface IReadingService : IBaseService<Reading>
{
    /// <summary>The reading history, newest first.</summary>
    Task<PagedResponse<ReadingResponse>> ListAsync(long userId, long meterId, ReadingListQuery query, CancellationToken ct = default);

    /// <summary>
    /// FR-09 / FR-10: the meter simulator sends readings of a meter. All are saved, or none.
    /// An exact repeat is skipped. Errors carry "readingIndex", the position of the first bad reading.
    /// </summary>
    Task<DeviceReadingsResult> AddFromDeviceAsync(long meterId, DeviceReadingsRequest request, CancellationToken ct = default);

    /// <summary>FR-09: all registered meters of all users with their newest reading, for the meter simulator.</summary>
    Task<IReadOnlyList<DeviceMeterResponse>> ListDeviceMetersAsync(CancellationToken ct = default);

    /// <summary>Administrators: adds a reading to any meter, e.g. to correct the simulator. It may be older than the last reading.</summary>
    Task<ReadingResult> AddAsAdminAsync(long meterId, AddReadingRequest request, CancellationToken ct = default);

    /// <summary>Administrators: deletes a wrong reading of any meter and updates the consumption.</summary>
    Task RemoveAsAdminAsync(long meterId, long readingId, CancellationToken ct = default);

    /// <summary>FR-11: adds one reading per day until today, continuing after the last reading.</summary>
    Task<SimulationResult> SimulateAsync(long userId, long meterId, SimulateReadingsRequest request, CancellationToken ct = default);
}
