using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts appliances and reference appliances to response DTOs.</summary>
public static class ApplianceMappings
{
    public static ApplianceReferenceResponse ToResponse(this ApplianceReference r) =>
        new(r.RefId, r.ApplianceType, r.Brand, r.Model, r.RatedPowerW);
}
