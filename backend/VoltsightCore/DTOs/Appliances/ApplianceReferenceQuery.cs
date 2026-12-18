using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Appliances;

/// <summary>?type=AIR_CONDITIONER: only the references of one type. Without it: all.</summary>
public class ApplianceReferenceQuery
{
    [AllowedValues(null, ApplianceTypes.AirConditioner, ApplianceTypes.Refrigerator, ApplianceTypes.WashingMachine,
        ApplianceTypes.WaterHeater, ApplianceTypes.ElectricHeater, ApplianceTypes.Television, ApplianceTypes.Oven,
        ApplianceTypes.Microwave, ApplianceTypes.Iron, ApplianceTypes.Lighting, ApplianceTypes.WaterPump, ApplianceTypes.Other,
        ErrorMessage = ApplianceTypes.ErrorMessage)]
    public string? Type { get; set; }
}
