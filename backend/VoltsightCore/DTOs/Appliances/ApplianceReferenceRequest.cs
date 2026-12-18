using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Appliances;

/// <summary>FR-25: add or change a reference appliance (a typical model and its power).</summary>
public class ApplianceReferenceRequest
{
    [Required, AllowedValues(ApplianceTypes.AirConditioner, ApplianceTypes.Refrigerator, ApplianceTypes.WashingMachine,
        ApplianceTypes.WaterHeater, ApplianceTypes.ElectricHeater, ApplianceTypes.Television, ApplianceTypes.Oven,
        ApplianceTypes.Microwave, ApplianceTypes.Iron, ApplianceTypes.Lighting, ApplianceTypes.WaterPump, ApplianceTypes.Other,
        ErrorMessage = ApplianceTypes.ErrorMessage)]
    public string ApplianceType { get; set; } = null!;

    /// <summary>Optional. Empty text is saved as no brand.</summary>
    [MaxLength(100)]
    public string? Brand { get; set; }

    /// <summary>Optional, e.g. "GWH18" or "1.5 ton inverter".</summary>
    [MaxLength(100)]
    public string? Model { get; set; }

    /// <summary>Rated power in watts, saved with 3 decimals.</summary>
    [Range(typeof(decimal), "0.001", "100000", ParseLimitsInInvariantCulture = true)]
    public decimal RatedPowerW { get; set; }
}
