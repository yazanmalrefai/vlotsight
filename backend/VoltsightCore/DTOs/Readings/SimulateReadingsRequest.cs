using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Readings;

/// <summary>FR-11: generate readings for a demo meter.</summary>
public class SimulateReadingsRequest
{
    /// <summary>How many days, ending today.</summary>
    [Required, Range(1, 365)]
    public int Days { get; set; }

    [Required, AllowedValues(SimulationProfiles.Low, SimulationProfiles.Typical, SimulationProfiles.High,
        ErrorMessage = "Profile must be LOW, TYPICAL or HIGH.")]
    public string Profile { get; set; } = null!;
}
