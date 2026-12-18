namespace VoltSight.Core.DTOs.Appliances;

/// <summary>The reference model an appliance is compared with.</summary>
public record ApplianceReferenceInfo(long RefId, string? Brand, string? Model, decimal RatedPowerW);
