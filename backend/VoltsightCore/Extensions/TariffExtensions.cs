using VoltSight.Core.Entities;

namespace VoltSight.Core.Extensions;

public static class TariffExtensions
{
    /// <summary>The published version of that day, or null. EffectiveTo is not included.</summary>
    public static TariffVersion? InForceOn(this IEnumerable<TariffVersion> published, DateOnly day) =>
        published.FirstOrDefault(v => v.EffectiveFrom <= day && (v.EffectiveTo is null || v.EffectiveTo > day));
}
