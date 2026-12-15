namespace VoltSight.Core.DTOs.Consumption;

/// <summary>Month is "2026-12". Days counts the days with data. IsComplete is true when the whole month is known.</summary>
public record MonthlyConsumptionResponse(string Month, decimal Kwh, int Days, bool IsComplete);
