using System.Globalization;
using VoltSight.Core.Entities;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>The structure checks of UC-10, step 3.</summary>
public class TariffValidator : ITariffValidator
{
    public IReadOnlyList<string> FindErrors(TariffVersion tariff, IReadOnlyList<SubscriberCategory> categories)
    {
        var errors = new List<string>();
        foreach (var category in categories.OrderBy(c => c.CategoryCode))
        {
            var tiers = tariff.Tiers.Where(t => t.CategoryCode == category.CategoryCode).OrderBy(t => t.TierNo).ToList();
            var deductions = tariff.Deductions.Where(d => d.CategoryCode == category.CategoryCode).OrderBy(d => d.MinKwh).ToList();
            errors.AddRange(TierErrors(tiers)
                .Concat(DeductionErrors(deductions, category.HasFixedDeduction))
                .Select(e => $"{category.CategoryCode}: {e}"));
        }
        return errors;
    }

    private static IEnumerable<string> TierErrors(List<TariffTier> tiers)
    {
        if (tiers.Count == 0)
        {
            yield return "there are no tiers.";
            yield break;
        }

        if (tiers[0].LowerKwh != 0)
            yield return "the first tier must start at 0 kWh.";
        if (tiers[^1].UpperKwh is not null)
            yield return "the last tier must be unlimited (upperKwh = null).";

        for (var i = 0; i < tiers.Count; i++)
        {
            if (tiers[i].TierNo != i + 1)
                yield return $"tier numbers must be 1, 2, 3 and so on (found {tiers[i].TierNo} in place {i + 1}).";
            if (i == 0)
                continue;

            var (end, start) = (tiers[i - 1].UpperKwh, tiers[i].LowerKwh);
            if (end is null)
                yield return $"tier {tiers[i - 1].TierNo} is unlimited but is not the last tier.";
            else if (end < start)
                yield return $"tiers have a gap between {Format(end.Value)} and {Format(start)} kWh.";
            else if (end > start)
                yield return $"tiers overlap between {Format(start)} and {Format(end.Value)} kWh.";
        }
    }

    private static IEnumerable<string> DeductionErrors(List<SubsidyDeduction> deductions, bool allowed)
    {
        if (deductions.Count > 0 && !allowed)
            yield return "this category has no fixed deduction.";
        if (deductions.Any(d => d.MinKwh % 1 != 0 || d.MaxKwh % 1 != 0))
            yield return "deduction ranges must be in whole kWh.";

        for (var i = 1; i < deductions.Count; i++)
        {
            if (deductions[i].MinKwh <= deductions[i - 1].MaxKwh)
                yield return $"deduction ranges overlap at {Format(deductions[i].MinKwh)} kWh.";
        }
    }

    private static string Format(decimal kwh) => kwh.ToString("0.###", CultureInfo.InvariantCulture);
}
