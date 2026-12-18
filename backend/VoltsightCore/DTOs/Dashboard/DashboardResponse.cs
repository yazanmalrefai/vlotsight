using VoltSight.Core.DTOs.Bills;

namespace VoltSight.Core.DTOs.Dashboard;

/// <summary>
/// Everything the home screen needs in one call. NextTier is null in the last tier or without a tariff;
/// Forecast is null when there is not enough data or no tariff; LastMonth is null without data.
/// DeviceStatus tells whether the meter simulator sends readings (MeterDeviceStatuses).
/// </summary>
public record DashboardResponse(
    DashboardMeter Meter,
    DashboardDay Today,
    DashboardMonthToDate MonthToDate,
    NextTier? NextTier,
    DashboardForecast? Forecast,
    DashboardLastMonth? LastMonth,
    DateTimeOffset? LastReadingAt,
    string DeviceStatus,
    int UnreadNotifications,
    string Disclaimer);
