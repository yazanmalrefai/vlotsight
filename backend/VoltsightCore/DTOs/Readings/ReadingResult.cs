using VoltSight.Core.DTOs.Bills;

namespace VoltSight.Core.DTOs.Readings;

/// <summary>
/// Answer to "add reading". ConsumptionSinceLastKwh is null for the first reading and after a meter replacement.
/// MonthToDateKwh and BillSummary are for the current month in Jordan. BillSummary is null when no tariff is in force.
/// </summary>
public record ReadingResult(ReadingResponse Reading, decimal? ConsumptionSinceLastKwh, decimal MonthToDateKwh, BillSummary? BillSummary);
