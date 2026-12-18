namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>The month-end forecast in short; the full one is at /api/meters/{meterId}/forecast.</summary>
public record DashboardForecast(decimal PredictedKwh, decimal PredictedJd, decimal LowJd, decimal HighJd, string Method);
