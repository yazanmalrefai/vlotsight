namespace VoltSight.Core.DTOs.Meters;

/// <summary>FR-07: CategoryAdjusted is true when the meter was saved as non-subsidized; Notice explains why.</summary>
public record MeterCreatedResponse(MeterResponse Meter, bool CategoryAdjusted, string? Notice);
