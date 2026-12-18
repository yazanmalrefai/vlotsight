using System.ComponentModel.DataAnnotations;

namespace VoltSight.MeterSimulator.Options;

/// <summary>The "Simulator" section of appsettings.json and meters.json. Checked when the program starts.</summary>
public class SimulatorOptions : IValidatableObject
{
    public const string Section = "Simulator";

    /// <summary>The address of the VoltSight API.</summary>
    [Required, Url]
    public string ServerUrl { get; set; } = "http://localhost:5254";

    /// <summary>Minutes between two readings: 60 as in the contract; lower it (down to 1) for a demo.</summary>
    [Range(1, 60)]
    public int IntervalMinutes { get; set; } = 60;

    /// <summary>After being off, missed readings are sent for at most this many hours; the use before that comes in one step.</summary>
    [Range(1, 24 * 365)]
    public int MaxCatchUpHours { get; set; } = 168;

    /// <summary>The memory of the meters. Empty: a file in the user's local application data folder.</summary>
    public string? StateFile { get; set; }

    public List<MeterOptions> Meters { get; set; } = [];

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (Meters.Count == 0)
            yield return new ValidationResult("Add at least one meter to meters.json (see meters.example.json).", [nameof(Meters)]);

        // The attributes of each meter are not checked by themselves, so they are checked here.
        foreach (var (meter, i) in Meters.Select((m, i) => (m, i)))
        {
            var errors = new List<ValidationResult>();
            Validator.TryValidateObject(meter, new ValidationContext(meter), errors, validateAllProperties: true);
            foreach (var error in errors)
                yield return new ValidationResult($"Meters[{i}] ({meter.Name}): {error.ErrorMessage}", [nameof(Meters)]);
        }

        foreach (var name in Meters.GroupBy(m => m.Name, StringComparer.OrdinalIgnoreCase).Where(g => g.Count() > 1).Select(g => g.Key))
            yield return new ValidationResult($"Two meters are called \"{name}\". Each name must be unique.", [nameof(Meters)]);
    }
}
