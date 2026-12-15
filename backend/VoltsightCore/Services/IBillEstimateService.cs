using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-13 to FR-16 and UC-05: the bills of the user's meters.</summary>
public interface IBillEstimateService : IBaseService<BillEstimate>
{
    /// <summary>The bill of the current month until today.</summary>
    Task<BillEstimateResponse> GetCurrentAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>The current bill in short, or null when no tariff is in force.</summary>
    Task<BillSummary?> GetCurrentSummaryAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>The bills of a year, newest first. Without a year: the current year.</summary>
    Task<IReadOnlyList<BillListItemResponse>> ListAsync(long userId, long meterId, int? year, CancellationToken ct = default);

    /// <summary>One bill, calculated with the tariff it was saved with.</summary>
    Task<BillEstimateResponse> GetAsync(long userId, long billId, CancellationToken ct = default);

    /// <summary>Calculates a bill without saving it.</summary>
    Task<BillEstimateResponse> CalculateAsync(CalculateBillRequest request, CancellationToken ct = default);
}
