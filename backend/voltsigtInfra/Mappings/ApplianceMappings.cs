using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts appliances and reference appliances to response DTOs, with the FR-23 estimates.</summary>
public static class ApplianceMappings
{
    /// <summary>The estimated month has 30 days, as in the contract.</summary>
    private const int DaysPerMonth = 30;

    public static ApplianceReferenceResponse ToResponse(this ApplianceReference r) =>
        new(r.RefId, r.ApplianceType, r.Brand, r.Model, r.RatedPowerW);

    /// <summary>
    /// The reference must be loaded. <paramref name="lastMonthKwh"/> is what the meter used in the last complete month,
    /// or null when that month is not known.
    /// </summary>
    public static ApplianceResponse ToResponse(this Appliance a, decimal? lastMonthKwh)
    {
        var dailyKwh = a.RatedPowerW * a.HoursPerDay / 1000m;
        var monthlyKwh = dailyKwh * DaysPerMonth;
        decimal? share = lastMonthKwh > 0 ? Round(monthlyKwh / lastMonthKwh.Value * 100m, 1) : null;

        return new ApplianceResponse(
            a.ApplianceId, a.MeterId, a.ApplianceType, a.RatedPowerW, a.HoursPerDay,
            a.Reference is null ? null : new ApplianceReferenceInfo(a.Reference.RefId, a.Reference.Brand, a.Reference.Model, a.Reference.RatedPowerW),
            Round(dailyKwh, 3), Round(monthlyKwh, 3), share,
            a.Reference is null ? null : Compare(a.RatedPowerW, a.Reference.RatedPowerW));
    }

    /// <summary>FR-23: the difference in percent of the reference; within ±10 % is "near".</summary>
    public static ApplianceComparison Compare(decimal powerW, decimal referencePowerW)
    {
        var difference = (powerW - referencePowerW) / referencePowerW * 100m;
        var status = difference < -ApplianceComparisonStatuses.NearPercent ? ApplianceComparisonStatuses.BelowReference
            : difference > ApplianceComparisonStatuses.NearPercent ? ApplianceComparisonStatuses.AboveReference
            : ApplianceComparisonStatuses.NearReference;
        return new ApplianceComparison(Round(difference, 1), status);
    }

    private static decimal Round(decimal value, int decimals) => Math.Round(value, decimals, MidpointRounding.AwayFromZero);
}
