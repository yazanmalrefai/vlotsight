namespace VoltSight.Core.DTOs.Bills;

/// <summary>The tariff a bill was calculated with.</summary>
public record BillTariff(long VersionId, string Name, DateOnly EffectiveFrom);
