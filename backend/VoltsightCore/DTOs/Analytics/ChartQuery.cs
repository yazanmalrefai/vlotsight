using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Common;

namespace VoltSight.Core.DTOs.Analytics;

/// <summary>FR-17: ?granularity=daily&amp;from=2026-12-01&amp;to=2026-12-31. The dates are optional.</summary>
public class ChartQuery : DateRangeQuery
{
    [AllowedValues(ChartGranularities.Daily, ChartGranularities.Monthly, ChartGranularities.Yearly,
        ErrorMessage = "Granularity must be daily, monthly or yearly.")]
    public string Granularity { get; set; } = ChartGranularities.Daily;
}
