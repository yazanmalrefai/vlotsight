namespace VoltSight.Core.DTOs.Bills;

/// <summary>The result of the bill calculation (Section 2.4 of the report). All amounts are rounded to fils.</summary>
public record BillCalculation(
    decimal TotalKwh,
    IReadOnlyList<BillLineResponse> Lines,
    decimal EnergyJd,
    decimal DeductionJd,
    BillCeiling Ceiling,
    IReadOnlyList<BillCharge> OtherCharges,
    decimal OtherChargesJd,
    decimal TotalJd,
    NextTier? NextTier);
