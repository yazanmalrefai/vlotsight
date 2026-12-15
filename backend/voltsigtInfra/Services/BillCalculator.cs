using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Entities;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>The calculation steps of Section 2.4 of the report. Every rate and limit comes from the tariff (NFR-05).</summary>
public class BillCalculator : IBillCalculator
{
    private const decimal FilsPerJd = 1000m;

    public BillCalculation Calculate(TariffVersion tariff, SubscriberCategory category, decimal kwh)
    {
        // Step 2 of Section 2.4: the tiers.
        var tiers = TiersOf(tariff, category.CategoryCode);
        var lines = ApplyTiers(tiers, kwh);
        var energy = lines.Sum(l => l.AmountJd);

        // Step 3: the fixed deduction, then the ceiling.
        var deduction = category.HasFixedDeduction ? Math.Min(FindDeduction(tariff, category.CategoryCode, kwh), energy) : 0;
        var net = energy - deduction;
        decimal? nonSubsidized = category.ApplyCeiling
            ? ApplyTiers(TiersOf(tariff, SubscriberCategories.NonSubsidized), kwh).Sum(l => l.AmountJd)
            : null;
        var ceilingApplied = net > nonSubsidized;
        if (ceilingApplied)
            net = nonSubsidized!.Value;

        // Step 4: other charges. A percentage is taken from the bill after the deduction and the ceiling.
        var charges = tariff.OtherCharges
            .OrderBy(c => c.ChargeId)
            .Select(c => new BillCharge(c.Name, c.ChargeType, c.Value,
                ToFils(c.ChargeType == ChargeTypes.Percent ? net * c.Value / 100 : c.Value)))
            .ToList();
        var chargesTotal = charges.Sum(c => c.AmountJd);

        return new BillCalculation(
            kwh, lines, energy, deduction, new BillCeiling(ceilingApplied, nonSubsidized),
            charges, chargesTotal, net + chargesTotal, FindNextTier(tiers, kwh));
    }

    private static List<TariffTier> TiersOf(TariffVersion tariff, string categoryCode)
    {
        var tiers = tariff.Tiers.Where(t => t.CategoryCode == categoryCode).OrderBy(t => t.TierNo).ToList();
        return tiers.Count > 0
            ? tiers
            : throw new InvalidOperationException($"Tariff version {tariff.VersionId} has no tiers for {categoryCode}.");
    }

    /// <summary>Each kWh pays the rate of the tier it falls in.</summary>
    private static List<BillLineResponse> ApplyTiers(List<TariffTier> tiers, decimal kwh)
    {
        var lines = new List<BillLineResponse>();
        var exact = 0m;
        var billed = 0m;
        foreach (var tier in tiers.Where(t => t.LowerKwh < kwh))
        {
            var kwhInTier = Math.Min(kwh, tier.UpperKwh ?? kwh) - tier.LowerKwh;

            // Rounding the running total (not each line) keeps the sum of the lines exact.
            exact += kwhInTier * tier.RateFils / FilsPerJd;
            var amount = ToFils(exact) - billed;
            billed += amount;

            lines.Add(new BillLineResponse(
                lines.Count + 1, tier.TierNo, tier.LowerKwh, tier.UpperKwh, kwhInTier, tier.RateFils, amount));
        }
        return lines;
    }

    /// <summary>
    /// The ranges are in whole kWh (51-200, 201-600). Part of a kWh counts as the next whole one,
    /// so 200.5 kWh is in 201-600, just as it is in the second tier when the first one ends at 200.
    /// </summary>
    private static decimal FindDeduction(TariffVersion tariff, string categoryCode, decimal kwh)
    {
        var wholeKwh = Math.Ceiling(kwh);
        return tariff.Deductions
            .FirstOrDefault(d => d.CategoryCode == categoryCode && d.MinKwh <= wholeKwh && wholeKwh <= d.MaxKwh)
            ?.AmountJd ?? 0;
    }

    /// <summary>FR-16. Returns null in the last tier.</summary>
    private static NextTier? FindNextTier(List<TariffTier> tiers, decimal kwh)
    {
        var current = tiers.FindLastIndex(t => t.LowerKwh < kwh);
        current = Math.Max(current, 0);   // 0 kWh: the first tier
        if (current == tiers.Count - 1)
            return null;

        var next = tiers[current + 1];
        return new NextTier(tiers[current].TierNo, next.TierNo, next.LowerKwh, next.LowerKwh - kwh, next.RateFils);
    }

    private static decimal ToFils(decimal jd) => Math.Round(jd, 3, MidpointRounding.AwayFromZero);
}
