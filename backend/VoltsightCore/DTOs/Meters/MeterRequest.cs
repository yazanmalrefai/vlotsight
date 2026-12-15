using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Meters;

/// <summary>FR-06: the meter fields the user can enter and edit.</summary>
public abstract class MeterRequest
{
    /// <summary>The number printed on the meter or the bill.</summary>
    [Required, StringLength(50)]
    public string MeterNumber { get; set; } = null!;

    [Required, Range(typeof(long), "1", "9223372036854775807")]
    public long CompanyId { get; set; }

    [Required, StringLength(10)]
    public string GovCode { get; set; } = null!;

    [Required, StringLength(30)]
    public string CategoryCode { get; set; } = null!;

    /// <summary>Optional friendly name, e.g. "Home".</summary>
    [StringLength(100)]
    public string? Nickname { get; set; }
}
