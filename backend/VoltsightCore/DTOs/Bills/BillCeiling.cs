namespace VoltSight.Core.DTOs.Bills;

/// <summary>FR-14: NonSubsidizedJd is the price of the same kWh without subsidy; null when the category has no ceiling.</summary>
public record BillCeiling(bool Applied, decimal? NonSubsidizedJd);
