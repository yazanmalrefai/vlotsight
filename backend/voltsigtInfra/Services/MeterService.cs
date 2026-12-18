using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-06, FR-07 and UC-03: the user's own meters.</summary>
public class MeterService(
    IMeterRepository repository,
    IReadingRepository readings,
    IDistributionCompanyRepository companies,
    IGovernorateRepository governorates,
    ISubscriberCategoryRepository categories,
    IBillUpdater billUpdater,
    IJordanCalendar calendar,
    IUnitOfWork unitOfWork)
    : BaseService<Meter>(repository, unitOfWork), IMeterService
{
    protected new IMeterRepository Repository { get; } = repository;

    public async Task<IReadOnlyList<MeterResponse>> ListAsync(long userId, CancellationToken ct = default)
    {
        var meters = await Repository.ListByUserAsync(userId, ct);
        var latest = await readings.GetLatestByMetersAsync(meters.Select(m => m.MeterId).ToList(), ct);
        return meters.Select(m => m.ToResponse(latest.GetValueOrDefault(m.MeterId), calendar.Now)).ToList();
    }

    public async Task<MeterResponse> GetAsync(long userId, long meterId, CancellationToken ct = default) =>
        await ToResponseAsync(await GetOwnedAsync(userId, meterId, ct), ct);

    public async Task<MeterCreatedResponse> AddAsync(long userId, CreateMeterRequest request, CancellationToken ct = default)
    {
        var meter = new Meter { UserId = userId, IsSimulated = request.IsSimulated };
        await ApplyAsync(meter, request, ct);

        // FR-07 / UC-03 alternative flow: the second subsidized meter is saved as non-subsidized.
        var adjusted = meter.CategoryCode == SubscriberCategories.Subsidized
                       && await Repository.UserHasSubsidizedMeterAsync(userId, ct);
        if (adjusted)
            meter.CategoryCode = SubscriberCategories.NonSubsidized;

        await Repository.AddAsync(meter, ct);
        await UnitOfWork.SaveChangesAsync(ct);

        return new MeterCreatedResponse(
            meter.ToResponse(lastReading: null, calendar.Now),
            adjusted,
            adjusted ? "You already have a subsidized meter. This meter was saved as non-subsidized." : null);
    }

    public async Task<MeterResponse> EditAsync(long userId, long meterId, UpdateMeterRequest request, CancellationToken ct = default)
    {
        await UnitOfWork.ExecuteInTransactionAsync(async token =>
        {
            await Repository.LockAsync(meterId, token);
            var meter = await GetOwnedAsync(userId, meterId, token);
            var categoryChanged = request.CategoryCode != meter.CategoryCode;

            // FR-07: only checked when the meter becomes subsidized, so editing the subsidized meter itself works.
            if (categoryChanged
                && request.CategoryCode == SubscriberCategories.Subsidized
                && await Repository.UserHasSubsidizedMeterAsync(userId, token))
                throw new ConflictException("You already have a subsidized meter.", ErrorCodes.SubsidizedMeterExists);

            await ApplyAsync(meter, request, token);
            await UnitOfWork.SaveChangesAsync(token);

            // The category decides the price, so the meter's bills are calculated again.
            if (categoryChanged)
                await billUpdater.UpdateMeterAsync(meterId, token);
        }, ct);

        return await GetAsync(userId, meterId, ct);
    }

    public async Task RemoveAsync(long userId, long meterId, CancellationToken ct = default)
    {
        // ON DELETE CASCADE in the database removes everything that belongs to the meter.
        Repository.Remove(await GetOwnedAsync(userId, meterId, ct));
        await UnitOfWork.SaveChangesAsync(ct);
    }

    public async Task<Meter> GetOwnedAsync(long userId, long meterId, CancellationToken ct = default) =>
        await Repository.GetByUserAsync(userId, meterId, ct)
        ?? throw new NotFoundException("The meter was not found.", ErrorCodes.MeterNotFound);

    /// <summary>Checks the request against the database, then copies it to the meter (shared by add and edit).</summary>
    private async Task ApplyAsync(Meter meter, MeterRequest request, CancellationToken ct)
    {
        var company = await companies.GetByIdAsync([request.CompanyId], ct)
            ?? throw InvalidReference("company");
        var governorate = await governorates.GetByIdAsync([request.GovCode], ct)
            ?? throw InvalidReference("governorate");
        if (!await categories.AnyAsync(c => c.CategoryCode == request.CategoryCode, ct))
            throw InvalidReference("category");

        var number = request.MeterNumber.Trim();
        if (await Repository.NumberExistsAsync(company.CompanyId, number, meter.MeterId, ct))
            throw new ConflictException("This meter number is already registered for this company.", ErrorCodes.MeterNumberTaken);

        meter.MeterNumber = number;
        meter.CompanyId = company.CompanyId;
        meter.Company = company;
        meter.GovCode = governorate.GovCode;
        meter.Governorate = governorate;
        meter.CategoryCode = request.CategoryCode;
        meter.Nickname = string.IsNullOrWhiteSpace(request.Nickname) ? null : request.Nickname.Trim();
    }

    private static BusinessRuleException InvalidReference(string field) =>
        new($"The selected {field} does not exist.", ErrorCodes.InvalidReference);

    private async Task<MeterResponse> ToResponseAsync(Meter meter, CancellationToken ct) =>
        meter.ToResponse((await readings.GetLatestByMetersAsync([meter.MeterId], ct)).GetValueOrDefault(meter.MeterId), calendar.Now);
}
