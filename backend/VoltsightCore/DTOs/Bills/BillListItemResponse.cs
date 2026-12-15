namespace VoltSight.Core.DTOs.Bills;

/// <summary>One row of the bill history. IsComplete is true when the readings cover the whole month.</summary>
public record BillListItemResponse(
    long BillId,
    DateOnly PeriodStart,
    DateOnly PeriodEnd,
    decimal TotalKwh,
    decimal TotalJd,
    bool IsProjection,
    bool IsComplete);
