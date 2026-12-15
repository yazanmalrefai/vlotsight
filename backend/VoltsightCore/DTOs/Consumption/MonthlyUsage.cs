namespace VoltSight.Core.DTOs.Consumption;

/// <summary>What one meter used in one month; the input of a bill. Not sent to the app.</summary>
public record MonthlyUsage(long MeterId, string CategoryCode, DateOnly Month, decimal Kwh);
