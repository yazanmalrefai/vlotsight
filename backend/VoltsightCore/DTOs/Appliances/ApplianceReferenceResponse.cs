namespace VoltSight.Core.DTOs.Appliances;

/// <summary>A reference appliance, for the lookup and the administration screens.</summary>
public record ApplianceReferenceResponse(long RefId, string ApplianceType, string? Brand, string? Model, decimal RatedPowerW);
