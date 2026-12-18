using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.DeviceReadings;

/// <summary>FR-09: the readings the meter simulator sends in one request, oldest first.</summary>
public class DeviceReadingsRequest : IValidatableObject
{
    public const int MaxReadings = 500;

    [Required, Length(1, MaxReadings), NoNullItems]
    public List<DeviceReadingItem>? Readings { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (Readings is null)
            yield break;

        for (var i = 1; i < Readings.Count; i++)
            if (Readings[i]?.ReadingAt is { } at && Readings[i - 1]?.ReadingAt is { } before && at <= before)
            {
                yield return new ValidationResult(
                    $"The readings must be sorted oldest first, each with a later time (reading {i}).", [nameof(Readings)]);
                yield break;
            }
    }
}
