using VoltSight.Core.DTOs.Bills;

namespace VoltSight.Core.DTOs.Alerts;

/// <summary>Everything the alert rules look at, for the current month of one meter.</summary>
/// <param name="Kwh">Used so far, including the unfinished day.</param>
/// <param name="Bill">The bill of Kwh. Null when no tariff is in force.</param>
/// <param name="ForecastJd">The expected bill of the whole month. Null without a forecast.</param>
/// <param name="CompleteKwh">Used until the last complete day.</param>
/// <param name="ExpectedHighKwh">
/// FR-21: the most the first forecast of the month expected until that same day. Null while it is too early to compare.
/// </param>
public record MonthStatus(decimal Kwh, BillCalculation? Bill, decimal? ForecastJd, decimal CompleteKwh, decimal? ExpectedHighKwh);
