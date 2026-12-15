using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>FR-25: an extra charge. Value is JD for FIXED and a percentage for PERCENT (5 = 5%).</summary>
public class TariffChargeDto
{
    [Required, StringLength(100)]
    public required string Name { get; init; }

    [Required, AllowedValues(ChargeTypes.Fixed, ChargeTypes.Percent, ErrorMessage = "ChargeType must be FIXED or PERCENT.")]
    public required string ChargeType { get; init; }

    [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
    public required decimal Value { get; init; }
}
