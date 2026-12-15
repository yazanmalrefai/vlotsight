using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>UC-10: checks that a tariff is complete, so a bill can be calculated for every category and any kWh.</summary>
public interface ITariffValidator
{
    /// <summary>One message per problem; empty when the tariff is complete.</summary>
    IReadOnlyList<string> FindErrors(TariffVersion tariff, IReadOnlyList<SubscriberCategory> categories);
}
