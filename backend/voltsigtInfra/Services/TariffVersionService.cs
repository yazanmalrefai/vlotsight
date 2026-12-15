using System.Globalization;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Tariffs;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-24 and UC-10: draft → test → active → archived.</summary>
public class TariffVersionService(
    ITariffVersionRepository repository,
    ISubscriberCategoryRepository categories,
    ITariffValidator validator,
    IBillCalculator calculator,
    IBillUpdater billUpdater,
    IUnitOfWork unitOfWork)
    : BaseService<TariffVersion>(repository, unitOfWork), ITariffVersionService
{
    protected new ITariffVersionRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<TariffListItemResponse>> ListAsync(CancellationToken ct = default) =>
        (await Repository.ListNewestFirstAsync(ct)).Select(v => v.ToListItem()).ToList();

    public async Task<TariffVersionResponse> GetAsync(long versionId, CancellationToken ct = default) =>
        (await FindAsync(versionId, ct)).ToResponse();

    public async Task<TariffVersionResponse> AddAsync(TariffVersionRequest request, CancellationToken ct = default)
    {
        await EnsureCategoriesExistAsync(
            request.Tiers.Select(t => t.CategoryCode).Concat(request.Deductions.Select(d => d.CategoryCode)), ct);

        var version = new TariffVersion();
        Fill(version, request);
        await Repository.AddAsync(version, ct);
        await UnitOfWork.SaveChangesAsync(ct);
        return version.ToResponse();
    }

    public async Task<TariffVersionResponse> EditAsync(long versionId, TariffVersionRequest request, CancellationToken ct = default)
    {
        await EnsureCategoriesExistAsync(
            request.Tiers.Select(t => t.CategoryCode).Concat(request.Deductions.Select(d => d.CategoryCode)), ct);

        return await ChangeDraftAsync(versionId, async (version, token) =>
        {
            // Delete the old rows first: the new ones may have the same tier numbers and names.
            version.Tiers.Clear();
            version.Deductions.Clear();
            version.OtherCharges.Clear();
            await UnitOfWork.SaveChangesAsync(token);

            Fill(version, request);
        }, ct);
    }

    public Task RemoveAsync(long versionId, CancellationToken ct = default) =>
        ChangeDraftAsync(versionId, (version, _) =>
        {
            Repository.Remove(version);
            return Task.CompletedTask;
        }, ct);

    public async Task<TariffTestResult> TestAsync(long versionId, TariffTestRequest request, CancellationToken ct = default) =>
        await RunTestAsync(await FindAsync(versionId, ct), request.Cases, ct);

    public Task<TariffVersionResponse> ActivateAsync(long versionId, TariffTestRequest request, CancellationToken ct = default) =>
        ChangeDraftAsync(versionId, async (version, token) =>
        {
            if (request.Cases.Count == 0)
                throw new ConflictException("Send at least one test case to activate a tariff.", ErrorCodes.TariffNotTested);

            var test = await RunTestAsync(version, request.Cases, token);
            if (!test.Passed)
                throw new ConflictException($"The tariff was not activated. {Describe(test)}", ErrorCodes.TariffTestFailed);

            var published = await Repository.ListAsync(v => v.Status != TariffStatuses.Draft, token);
            if (published.Any(v => v.EffectiveFrom >= version.EffectiveFrom))
                throw new ConflictException(
                    "A published tariff starts on the same day or later. A new tariff must start after it.", ErrorCodes.TariffOverlap);

            // End the previous version first: the database refuses two published versions on the same day.
            if (await Repository.FirstOrDefaultAsync(v => v.Status == TariffStatuses.Active, token) is { } previous)
            {
                previous.EffectiveTo = version.EffectiveFrom;
                previous.Status = TariffStatuses.Archived;
                await UnitOfWork.SaveChangesAsync(token);
            }

            version.Status = TariffStatuses.Active;
            await UnitOfWork.SaveChangesAsync(token);

            await billUpdater.UpdateAllFromAsync(version.EffectiveFrom, token);
        }, ct);

    private async Task<TariffVersion> FindAsync(long versionId, CancellationToken ct) =>
        await Repository.GetWithDetailsAsync(versionId, ct)
        ?? throw new NotFoundException("The tariff version was not found.", ErrorCodes.TariffNotFound);

    /// <summary>Changes a draft in one transaction. Tariffs are locked first, so a draft cannot change while it is being activated.</summary>
    private async Task<TariffVersionResponse> ChangeDraftAsync(
        long versionId, Func<TariffVersion, CancellationToken, Task> change, CancellationToken ct)
    {
        TariffVersion version = null!;
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            await Repository.LockForChangeAsync(token);
            version = await FindAsync(versionId, token);
            if (version.Status != TariffStatuses.Draft)
                throw new ConflictException("Only a draft can be changed, deleted or activated.", ErrorCodes.TariffNotDraft);

            await change(version, token);
        }, ct);
        return version.ToResponse();
    }

    private static void Fill(TariffVersion version, TariffVersionRequest request)
    {
        version.Name = request.Name.Trim();
        version.DecisionRef = string.IsNullOrWhiteSpace(request.DecisionRef) ? null : request.DecisionRef.Trim();
        version.EffectiveFrom = request.EffectiveFrom!.Value;
        version.Tiers = request.Tiers.Select(t => t.ToEntity()).ToList();
        version.Deductions = request.Deductions.Select(d => d.ToEntity()).ToList();
        version.OtherCharges = request.OtherCharges.Select(c => c.ToEntity()).ToList();
    }

    private async Task<TariffTestResult> RunTestAsync(TariffVersion version, List<TariffTestCase> cases, CancellationToken ct)
    {
        var all = await EnsureCategoriesExistAsync(cases.Select(c => c.CategoryCode), ct);

        var structureErrors = validator.FindErrors(version, all);
        if (structureErrors.Count > 0)
            return new TariffTestResult(false, structureErrors, []);

        var results = cases.Select(c =>
        {
            var actual = calculator.Calculate(version, all.First(x => x.CategoryCode == c.CategoryCode), c.Kwh).TotalJd;
            return new TariffTestCaseResult(c.CategoryCode, c.Kwh, c.ExpectedJd, actual, actual == c.ExpectedJd);
        }).ToList();
        return new TariffTestResult(results.All(r => r.Passed), [], results);
    }

    /// <summary>Returns all categories.</summary>
    private async Task<IReadOnlyList<SubscriberCategory>> EnsureCategoriesExistAsync(IEnumerable<string> codes, CancellationToken ct)
    {
        var all = await categories.ListAllAsync(ct);
        var unknown = codes.Except(all.Select(c => c.CategoryCode)).FirstOrDefault();
        return unknown is null
            ? all
            : throw new BusinessRuleException($"The category '{unknown}' does not exist.", ErrorCodes.InvalidReference);
    }

    private static string Describe(TariffTestResult test) => string.Join(" ", test.StructureErrors.Concat(
        test.Cases.Where(c => !c.Passed).Select(c => string.Create(CultureInfo.InvariantCulture,
            $"{c.CategoryCode} {c.Kwh:0.###} kWh: expected {c.ExpectedJd:0.000} JD, calculated {c.ActualJd:0.000} JD."))));
}
