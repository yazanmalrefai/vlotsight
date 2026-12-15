namespace VoltSight.Core.DTOs.Bills;

/// <summary>FR-15: the kWh that fall in one tier. FromKwh is exclusive, ToKwh inclusive; null means unlimited.</summary>
public record BillLineResponse(
    int LineNo,
    int TierNo,
    decimal FromKwh,
    decimal? ToKwh,
    decimal Kwh,
    decimal RateFils,
    decimal AmountJd);
