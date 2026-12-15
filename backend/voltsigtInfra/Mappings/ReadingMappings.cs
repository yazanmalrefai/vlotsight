using VoltSight.Core.DTOs.Consumption;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts readings and daily consumption to response DTOs.</summary>
public static class ReadingMappings
{
    public static ReadingResponse ToResponse(this Reading r) =>
        new(r.ReadingId, r.ReadingKwh, r.ReadingAt, r.Source, r.IsReplacement);

    public static DailyConsumptionResponse ToResponse(this DailyConsumption d) =>
        new(d.Day, d.Kwh, d.IsInterpolated);
}
