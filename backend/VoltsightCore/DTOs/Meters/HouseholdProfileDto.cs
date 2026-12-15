using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Meters;

/// <summary>FR-08: the home behind a meter. Every field is optional. Used for both the request and the response.</summary>
public class HouseholdProfileDto
{
    /// <summary>People living in the home.</summary>
    [Range(1, int.MaxValue)]
    public int? Occupants { get; set; }

    /// <summary>Home area in square metres, saved with 2 decimals.</summary>
    [Range(typeof(decimal), "0.01", "99999999.99", ParseLimitsInInvariantCulture = true)]
    public decimal? AreaM2 { get; set; }

    public bool? HasAc { get; set; }

    [AllowedValues(null, WaterHeaterTypes.Electric, WaterHeaterTypes.Solar, WaterHeaterTypes.Gas, WaterHeaterTypes.None,
        ErrorMessage = "WaterHeaterType must be ELECTRIC, SOLAR, GAS or NONE.")]
    public string? WaterHeaterType { get; set; }

    [AllowedValues(null, HeatingTypes.Electric, HeatingTypes.Gas, HeatingTypes.Diesel, HeatingTypes.None,
        ErrorMessage = "HeatingType must be ELECTRIC, GAS, DIESEL or NONE.")]
    public string? HeatingType { get; set; }
}
