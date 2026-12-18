using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-25: the reference appliances that users compare their own appliances with.</summary>
public class ApplianceReferenceService(IApplianceReferenceRepository repository, IUnitOfWork unitOfWork)
    : BaseService<ApplianceReference>(repository, unitOfWork), IApplianceReferenceService
{
    protected new IApplianceReferenceRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<ApplianceReferenceResponse>> ListAsync(string? applianceType, CancellationToken ct = default) =>
        (await Repository.ListByTypeAsync(applianceType, ct)).Select(r => r.ToResponse()).ToList();

    public async Task<ApplianceReferenceResponse> AddAsync(ApplianceReferenceRequest request, CancellationToken ct = default)
    {
        var reference = new ApplianceReference();
        Fill(reference, request);
        await EnsureUniqueAsync(reference, null, ct);
        await Repository.AddAsync(reference, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return reference.ToResponse();
    }

    public async Task<ApplianceReferenceResponse> ChangeAsync(long refId, ApplianceReferenceRequest request, CancellationToken ct = default)
    {
        var reference = await GetAsync(refId, ct);
        Fill(reference, request);
        await EnsureUniqueAsync(reference, refId, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return reference.ToResponse();
    }

    public async Task RemoveAsync(long refId, CancellationToken ct = default)
    {
        var reference = await GetAsync(refId, ct);
        // The database clears appliance.ref_id (ON DELETE SET NULL); the appliances keep their own power.
        Repository.Remove(reference);
        await UnitOfWork.SaveChangesAsync(ct);
    }

    private async Task<ApplianceReference> GetAsync(long refId, CancellationToken ct) =>
        await Repository.GetByIdAsync([refId], ct)
        ?? throw new NotFoundException("The reference appliance was not found.", ErrorCodes.ApplianceReferenceNotFound);

    private async Task EnsureUniqueAsync(ApplianceReference reference, long? exceptRefId, CancellationToken ct)
    {
        if (await Repository.ExistsAsync(reference.ApplianceType, reference.Brand, reference.Model, exceptRefId, ct))
            throw new ConflictException(
                "A reference appliance with this type, brand and model already exists.", ErrorCodes.ApplianceReferenceExists);
    }

    private static void Fill(ApplianceReference reference, ApplianceReferenceRequest request)
    {
        reference.ApplianceType = request.ApplianceType;
        reference.Brand = Clean(request.Brand);
        reference.Model = Clean(request.Model);
        reference.RatedPowerW = Math.Round(request.RatedPowerW, 3, MidpointRounding.AwayFromZero);
    }

    /// <summary>Spaces around the text are removed; empty text means "not given".</summary>
    private static string? Clean(string? text) => string.IsNullOrWhiteSpace(text) ? null : text.Trim();
}
