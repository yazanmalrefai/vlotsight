namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>A tariff version with everything in it. EffectiveTo is exclusive; null means open-ended.</summary>
public record TariffVersionResponse(
    long VersionId,
    string Name,
    string? DecisionRef,
    DateOnly EffectiveFrom,
    DateOnly? EffectiveTo,
    string Status,
    IReadOnlyList<TariffTierDto> Tiers,
    IReadOnlyList<TariffDeductionDto> Deductions,
    IReadOnlyList<TariffChargeDto> OtherCharges);
