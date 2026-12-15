using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>A fixed deduction for a range of whole kWh; both ends are included.</summary>
public class TariffDeductionDto
{
    [Required, StringLength(30)]
    public required string CategoryCode { get; init; }

    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public required decimal MinKwh { get; init; }

    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public required decimal MaxKwh { get; init; }

    [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
    public required decimal AmountJd { get; init; }
}
