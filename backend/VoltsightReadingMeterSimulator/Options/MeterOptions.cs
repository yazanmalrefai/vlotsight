using System.ComponentModel.DataAnnotations;
using VoltSight.MeterSimulator.Models;

namespace VoltSight.MeterSimulator.Options;

/// <summary>One meter that the simulator plays, from meters.json.</summary>
public class MeterOptions
{
    /// <summary>A name for the console and the memory file, e.g. "Home". Must be unique.</summary>
    [Required, StringLength(50)]
    public string Name { get; set; } = "";

    /// <summary>The key made in the app ("Connect the simulator"). It decides which meter the readings are for.</summary>
    [Required, RegularExpression(@"^vsdk_\d+_[A-Za-z0-9]{32}$", ErrorMessage = "The device key must look like vsdk_12_ followed by 32 letters and digits.")]
    public string DeviceKey { get; set; } = "";

    /// <summary>The number on the meter at the first reading: the last reading shown in the app, or any number for a new meter.</summary>
    [Range(0, 99_999_999)]
    public decimal StartKwh { get; set; }

    /// <summary>How much the home uses: LOW (about 150 kWh a month), TYPICAL (about 370) or HIGH (about 700).</summary>
    [Required, AllowedValues(UsageProfiles.Low, UsageProfiles.Typical, UsageProfiles.High, ErrorMessage = "Profile must be LOW, TYPICAL or HIGH.")]
    public string Profile { get; set; } = UsageProfiles.Typical;
}
