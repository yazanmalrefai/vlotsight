using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.DeviceReadings;

/// <summary>FR-09: one number sent by the meter simulator. Nullable + [Required], so a missing value is an error and not 0.</summary>
public class DeviceReadingItem
{
    /// <summary>The number on the meter (total kWh), saved with 3 decimals.</summary>
    [Required, Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public decimal? ReadingKwh { get; set; }

    /// <summary>When the number was read. Send it in UTC, e.g. 2026-12-18T10:00:00Z.</summary>
    [Required]
    public DateTimeOffset? ReadingAt { get; set; }

    /// <summary>FR-10: true only on the first reading of a new meter.</summary>
    public bool IsReplacement { get; set; }
}
