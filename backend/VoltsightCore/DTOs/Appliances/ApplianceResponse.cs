namespace VoltSight.Core.DTOs.Appliances;

/// <summary>
/// FR-23: an appliance with its estimated use. ShareOfMonthPercent compares the estimate with last month's real
/// consumption; it is null when last month is not complete. Reference and Comparison are null without a reference model.
/// </summary>
public record ApplianceResponse(
    long ApplianceId,
    long MeterId,
    string ApplianceType,
    decimal RatedPowerW,
    decimal HoursPerDay,
    ApplianceReferenceInfo? Reference,
    decimal EstimatedDailyKwh,
    decimal EstimatedMonthlyKwh,
    decimal? ShareOfMonthPercent,
    ApplianceComparison? Comparison);
