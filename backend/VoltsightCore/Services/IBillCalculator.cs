using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>FR-13 to FR-16: calculates a monthly bill. Works without a database, so it can be tested alone.</summary>
public interface IBillCalculator
{
    /// <summary>The tariff must be loaded with its tiers, deductions and other charges.</summary>
    BillCalculation Calculate(TariffVersion tariff, SubscriberCategory category, decimal kwh);
}
