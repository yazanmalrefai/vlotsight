using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Readings;

/// <summary>FR-09: a number read from the meter. Nullable + [Required], so a missing value is an error and not 0.</summary>
public class AddReadingRequest
{
    /// <summary>The number shown on the meter (total kWh since it was installed), saved with 3 decimals.</summary>
    [Required, Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public decimal? ReadingKwh { get; set; }

    /// <summary>When the meter was read. Send it with a time zone, e.g. 2026-12-13T19:30:00+03:00.</summary>
    [Required]
    public DateTimeOffset? ReadingAt { get; set; }

    /// <summary>FR-10: true for the first reading of a new meter that replaced the old one.</summary>
    public bool IsReplacement { get; set; }
}
