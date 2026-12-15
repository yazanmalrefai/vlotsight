using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts meters to response DTOs. Company and Governorate must be loaded.</summary>
public static class MeterMappings
{
    public static MeterResponse ToResponse(this Meter m, Reading? lastReading) => new(
        m.MeterId,
        m.MeterNumber,
        m.Nickname,
        m.CategoryCode,
        m.Company.ToResponse(),
        m.Governorate.ToResponse(),
        m.IsSimulated,
        m.HouseholdProfile is not null,
        lastReading is null ? null : new LastReadingResponse(lastReading.ReadingId, lastReading.ReadingKwh, lastReading.ReadingAt));
}
