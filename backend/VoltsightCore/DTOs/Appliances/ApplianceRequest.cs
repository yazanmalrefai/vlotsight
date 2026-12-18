using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Appliances;

/// <summary>FR-23: add or change an appliance of a meter. Send all fields.</summary>
public class ApplianceRequest : IValidatableObject
{
    [Required, AllowedValues(ApplianceTypes.AirConditioner, ApplianceTypes.Refrigerator, ApplianceTypes.WashingMachine,
        ApplianceTypes.WaterHeater, ApplianceTypes.ElectricHeater, ApplianceTypes.Television, ApplianceTypes.Oven,
        ApplianceTypes.Microwave, ApplianceTypes.Iron, ApplianceTypes.Lighting, ApplianceTypes.WaterPump, ApplianceTypes.Other,
        ErrorMessage = ApplianceTypes.ErrorMessage)]
    public string ApplianceType { get; set; } = null!;

    /// <summary>Optional: the reference model to compare with, from /api/lookups/appliance-references.</summary>
    public long? RefId { get; set; }

    /// <summary>Rated power in watts, saved with 3 decimals. When left out, the power of the reference model is used.</summary>
    [Range(typeof(decimal), "0.001", "100000", ParseLimitsInInvariantCulture = true)]
    public decimal? RatedPowerW { get; set; }

    /// <summary>Hours of use on a normal day, saved with 2 decimals.</summary>
    [Required, Range(typeof(decimal), "0", "24", ParseLimitsInInvariantCulture = true)]
    public decimal? HoursPerDay { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext context)
    {
        if (RatedPowerW is null && RefId is null)
            yield return new("RatedPowerW is required when no RefId is given.", [nameof(RatedPowerW)]);
    }
}
