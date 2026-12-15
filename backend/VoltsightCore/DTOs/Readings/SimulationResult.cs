namespace VoltSight.Core.DTOs.Readings;

public record SimulationResult(int GeneratedCount, DateOnly From, DateOnly To, decimal AverageDailyKwh);
