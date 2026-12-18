namespace VoltSight.Core.DTOs.Appliances;

/// <summary>
/// FR-23: the appliance's power compared with its reference model. DifferencePercent is relative to the reference;
/// Status is BELOW_REFERENCE, NEAR_REFERENCE (within ±10 %) or ABOVE_REFERENCE.
/// </summary>
public record ApplianceComparison(decimal DifferencePercent, string Status);
