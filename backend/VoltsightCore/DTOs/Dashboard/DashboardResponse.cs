using VoltSight.Core.DTOs.Bills;

namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>
/// Everything the home screen needs in one call. NextTier is null in the last tier or without a tariff;
/// Forecast is null when there is not enough data or no tariff; LastMonth is null without data.
/// </summary>
public record DashboardResponse(
    DashboardMeter Meter,
    DashboardDay Today,
    DashboardMonthToDate MonthToDate,
    NextTier? NextTier,
    DashboardForecast? Forecast,
    DashboardLastMonth? LastMonth,
    DateTimeOffset? LastReadingAt,
    int UnreadNotifications,
    string Disclaimer);
