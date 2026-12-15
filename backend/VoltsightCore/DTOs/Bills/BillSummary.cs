namespace VoltSight.Core.DTOs.Bills;

/// <summary>UC-04: the current month's bill in short. RemainingKwhInTier is null in the last tier.</summary>
public record BillSummary(decimal TotalJd, int CurrentTierNo, decimal? RemainingKwhInTier);
