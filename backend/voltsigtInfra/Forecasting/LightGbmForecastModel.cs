using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Forecasting;

/// <summary>A model version: three LightGBM models for the low, the expected and the high value.</summary>
public sealed class LightGbmForecastModel(LightGbmTrees lower, LightGbmTrees point, LightGbmTrees upper) : IForecastModel
{
    /// <summary>The inputs in the order of the training (FEATURES in the Python project).</summary>
    private static readonly string[] FeatureNames =
        ["day", "days_left", "month", "days_in_month", "month_to_date", "average_so_far", "recent_mean_7", "recent_mean_30"];

    /// <summary>Reads lower.txt, point.txt and upper.txt.</summary>
    public static LightGbmForecastModel Load(string folder)
    {
        LightGbmTrees Read(string file) => LightGbmTrees.Parse(File.ReadLines(Path.Combine(folder, file)), FeatureNames);
        return new LightGbmForecastModel(Read("lower.txt"), Read("point.txt"), Read("upper.txt"));
    }

    public DailyRates Predict(ForecastFeatures f)
    {
        double[] x = [f.Day, f.DaysLeft, f.Month, f.DaysInMonth, f.MonthToDate, f.AverageSoFar, f.RecentMean7, f.RecentMean30];

        // Same steps as in the Python project: no negative use, and the expected value is always inside the range.
        var predicted = Math.Max(point.Predict(x), 0);
        var a = Math.Max(lower.Predict(x), 0);
        var b = Math.Max(upper.Predict(x), 0);
        return new DailyRates(Math.Min(predicted, Math.Min(a, b)), predicted, Math.Max(predicted, Math.Max(a, b)));
    }
}
