using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>UC-10: the bill the administrator expects for a number of kWh, e.g. from an official example.</summary>
public class TariffTestCase
{
    [Required, StringLength(30)]
    public required string CategoryCode { get; init; }

    [Range(typeof(decimal), "0", "1000000", ParseLimitsInInvariantCulture = true)]
    public required decimal Kwh { get; init; }

    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public required decimal ExpectedJd { get; init; }
}
