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

/// <summary>FR-08: the household profile of one of the user's meters.</summary>
public class HouseholdProfileService(
    IHouseholdProfileRepository repository,
    IMeterService meters,
    IUnitOfWork unitOfWork)
    : BaseService<HouseholdProfile>(repository, unitOfWork), IHouseholdProfileService
{
    protected new IHouseholdProfileRepository Repository { get; } = repository;

    public async Task<HouseholdProfileDto> GetAsync(long userId, long meterId, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);
        return meter.HouseholdProfile?.ToDto()
            ?? throw new NotFoundException("The household profile has not been filled in yet.", ErrorCodes.HouseholdProfileNotFound);
    }

    public async Task<HouseholdProfileDto> SaveAsync(long userId, long meterId, HouseholdProfileDto request, CancellationToken ct = default)
    {
        var meter = await meters.GetOwnedAsync(userId, meterId, ct);

        var profile = meter.HouseholdProfile;
        if (profile is null)
        {
            profile = new HouseholdProfile { MeterId = meter.MeterId };
            await Repository.AddAsync(profile, ct);
        }

        profile.Occupants = request.Occupants;
        // Same rounding as the NUMERIC(10,2) column, so the response equals what is stored.
        profile.AreaM2 = request.AreaM2 is { } area ? Math.Round(area, 2, MidpointRounding.AwayFromZero) : null;
        profile.HasAc = request.HasAc;
        profile.WaterHeaterType = request.WaterHeaterType;
        profile.HeatingType = request.HeatingType;

        await UnitOfWork.SaveChangesAsync(ct);
        return profile.ToDto();
    }
}
