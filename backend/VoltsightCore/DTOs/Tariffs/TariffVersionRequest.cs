using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>
/// FR-24: the fields of a draft. A draft may be incomplete (the test finds that),
/// but it must be something the database can store; Validate checks this.
/// </summary>
public class TariffVersionRequest : IValidatableObject
{
    [Required, StringLength(150)]
    public string Name { get; set; } = null!;

    /// <summary>The official decision, e.g. "EMRC decision 2027/14".</summary>
    [StringLength(500)]
    public string? DecisionRef { get; set; }

    /// <summary>The first day of the new tariff. Always the first day of a month, because a bill covers a month.</summary>
    [Required]
    public DateOnly? EffectiveFrom { get; set; }

    [Required, MinLength(1), MaxLength(100), NoNullItems]
    public List<TariffTierDto> Tiers { get; set; } = null!;

    [MaxLength(100), NoNullItems]
    public List<TariffDeductionDto> Deductions { get; set; } = [];

    [MaxLength(20), NoNullItems]
    public List<TariffChargeDto> OtherCharges { get; set; } = [];

    public IEnumerable<ValidationResult> Validate(ValidationContext context)
    {
        if (EffectiveFrom!.Value.Day != 1)
            yield return new("The tariff must start on the first day of a month.", [nameof(EffectiveFrom)]);
        if (EffectiveFrom.Value.Year is < DateRangeRules.MinYear or > DateRangeRules.MaxYear)
            yield return new($"The year must be between {DateRangeRules.MinYear} and {DateRangeRules.MaxYear}.", [nameof(EffectiveFrom)]);

        if (Tiers.Any(t => t.UpperKwh <= t.LowerKwh))
            yield return new("UpperKwh must be greater than LowerKwh.", [nameof(Tiers)]);
        if (HasDuplicates(Tiers, t => (t.CategoryCode, t.TierNo)))
            yield return new("A category has the same tier number twice.", [nameof(Tiers)]);

        if (Deductions.Any(d => d.MaxKwh < d.MinKwh))
            yield return new("MaxKwh must not be less than MinKwh.", [nameof(Deductions)]);
        if (HasDuplicates(Deductions, d => (d.CategoryCode, d.MinKwh, d.MaxKwh)))
            yield return new("A category has the same range twice.", [nameof(Deductions)]);

        if (OtherCharges.Any(c => c.ChargeType == ChargeTypes.Percent && c.Value > 100))
            yield return new("A percentage must not be more than 100.", [nameof(OtherCharges)]);
        if (HasDuplicates(OtherCharges, c => c.Name.Trim()))
            yield return new("Two charges have the same name.", [nameof(OtherCharges)]);
    }

    private static bool HasDuplicates<T, TKey>(List<T> items, Func<T, TKey> key) =>
        items.DistinctBy(key).Count() != items.Count;
}
