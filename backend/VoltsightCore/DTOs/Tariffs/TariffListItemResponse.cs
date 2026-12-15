namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>One row of the tariff list.</summary>
public record TariffListItemResponse(long VersionId, string Name, DateOnly EffectiveFrom, DateOnly? EffectiveTo, string Status);
