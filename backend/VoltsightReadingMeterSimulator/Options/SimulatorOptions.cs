using System.ComponentModel.DataAnnotations;
using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Options;

/// <summary>The "Simulator" section of appsettings.json. Checked when the program starts.</summary>
public class SimulatorOptions
{
    public const string Section = "Simulator";

    /// <summary>The address of the VoltSight API. It must be on this computer.</summary>
    [Required, Url]
    public string ServerUrl { get; set; } = "http://localhost:5254";

    /// <summary>Seconds between two readings of a meter.</summary>
    [Range(5, 3600)]
    public int IntervalSeconds { get; set; } = 30;

    /// <summary>How much each home uses: LOW (about 150 kWh a month), TYPICAL (about 370) or HIGH (about 700).</summary>
    [Required, AllowedValues(UsageProfiles.Low, UsageProfiles.Typical, UsageProfiles.High, ErrorMessage = "Profile must be LOW, TYPICAL or HIGH.")]
    public string Profile { get; set; } = UsageProfiles.Typical;

    /// <summary>Set by the API when it starts the simulator: the simulator stops when this process stops.</summary>
    public int? ParentProcessId { get; set; }
}
