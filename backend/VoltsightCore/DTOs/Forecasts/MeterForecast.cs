using VoltSight.Core.Entities;
using VoltSight.Core.Extensions;

namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>The forecast that a meter's readings allow.</summary>
/// <param name="AsOf">The last complete day with readings.</param>
/// <param name="CompleteDays">How many complete days this month has until AsOf.</param>
/// <param name="CompleteKwh">The use of those days.</param>
/// <param name="Month">The expected kWh of the whole month. Null when there are too few complete days.</param>
/// <param name="Model">The model that made it. Null when the daily average was used.</param>
public record MeterForecast(DateOnly AsOf, int CompleteDays, decimal CompleteKwh, MonthForecast? Month, ModelVersion? Model)
{
    /// <summary>The most that this forecast expects until a later day of the month. Null when there is no forecast.</summary>
    public decimal? HighUntil(DateOnly day)
    {
        if (Month is null)
            return null;

        var perDay = (Month.HighKwh - CompleteKwh) / (AsOf.EndOfMonth().Day - CompleteDays);
        return Math.Round(CompleteKwh + perDay * (day.DayNumber - AsOf.DayNumber), 3, MidpointRounding.AwayFromZero);
    }
}
