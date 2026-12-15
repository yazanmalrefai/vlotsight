namespace VoltSight.Core.DTOs.Bills;

/// <summary>FR-16: how many kWh are left before the next, more expensive tier.</summary>
public record NextTier(int CurrentTierNo, int NextTierNo, decimal StartsAfterKwh, decimal RemainingKwh, decimal NextRateFils);
