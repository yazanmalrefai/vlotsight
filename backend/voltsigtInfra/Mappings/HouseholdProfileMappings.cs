using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

public static class HouseholdProfileMappings
{
    public static HouseholdProfileDto ToDto(this HouseholdProfile p) => new()
    {
        Occupants = p.Occupants,
        AreaM2 = p.AreaM2,
        HasAc = p.HasAc,
        WaterHeaterType = p.WaterHeaterType,
        HeatingType = p.HeatingType,
    };
}
