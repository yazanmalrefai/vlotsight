using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;

namespace VoltSight.Core.DTOs.Analytics;

/// <summary>FR-18: a preset, or the dates of two periods. Without anything: this month and last month.</summary>
public class ComparisonQuery : IValidatableObject
{
    [AllowedValues(null, ComparisonPresets.ThisMonthVsLastMonth, ComparisonPresets.ThisMonthVsSameMonthLastYear,
        ErrorMessage = "Unknown preset.")]
    public string? Preset { get; set; }

    public DateOnly? AFrom { get; set; }
    public DateOnly? ATo { get; set; }
    public DateOnly? BFrom { get; set; }
    public DateOnly? BTo { get; set; }

    public bool HasDates => AFrom is not null || ATo is not null || BFrom is not null || BTo is not null;

    public IEnumerable<ValidationResult> Validate(ValidationContext context)
    {
        if (!HasDates)
            yield break;

        if (Preset is not null)
            yield return new("Send a preset or dates, not both.", [nameof(Preset)]);
        if (AFrom is null || ATo is null || BFrom is null || BTo is null)
            yield return new("All four dates are required: aFrom, aTo, bFrom, bTo.", [nameof(AFrom)]);
    }
}
