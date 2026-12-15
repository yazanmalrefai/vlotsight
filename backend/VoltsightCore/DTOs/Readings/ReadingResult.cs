namespace VoltSight.Core.DTOs.Readings;

/// <summary>
/// Answer to "add reading". ConsumptionSinceLastKwh is null for the first reading and after a meter replacement.
/// MonthToDateKwh is for the current month in Jordan.
/// </summary>
public record ReadingResult(ReadingResponse Reading, decimal? ConsumptionSinceLastKwh, decimal MonthToDateKwh);
