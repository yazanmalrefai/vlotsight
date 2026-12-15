using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>One tier. LowerKwh is exclusive, UpperKwh inclusive; null means unlimited. "required" refuses a missing field.</summary>
public class TariffTierDto
{
    [Required, StringLength(30)]
    public required string CategoryCode { get; init; }

    [Range(1, 100)]
    public required int TierNo { get; init; }

    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public required decimal LowerKwh { get; init; }

    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public required decimal? UpperKwh { get; init; }

    /// <summary>Price in fils per kWh.</summary>
    [Range(typeof(decimal), "0", "100000", ParseLimitsInInvariantCulture = true)]
    public required decimal RateFils { get; init; }
}
