namespace VoltSight.Core.DTOs.Bills;

/// <summary>FR-13 to FR-16: a full bill. BillId and MeterId are null when the bill is not saved (calculator).</summary>
public record BillEstimateResponse(
    long? BillId,
    long? MeterId,
    DateOnly PeriodStart,
    DateOnly PeriodEnd,
    bool IsProjection,
    string CategoryCode,
    BillTariff Tariff,
    decimal TotalKwh,
    IReadOnlyList<BillLineResponse> Lines,
    decimal EnergyJd,
    decimal DeductionJd,
    BillCeiling Ceiling,
    IReadOnlyList<BillCharge> OtherCharges,
    decimal OtherChargesJd,
    decimal TotalJd,
    NextTier? NextTier,
    string Disclaimer);
