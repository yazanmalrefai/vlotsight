namespace VoltSight.Core.DTOs.Consumption;

/// <summary>IsInterpolated is true when there was no reading that day, so the value is an estimate.</summary>
public record DailyConsumptionResponse(DateOnly Day, decimal Kwh, bool IsInterpolated);
