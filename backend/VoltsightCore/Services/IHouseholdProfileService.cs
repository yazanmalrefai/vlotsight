using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>FR-08: the household profile of one of the user's meters.</summary>
public interface IHouseholdProfileService : IBaseService<HouseholdProfile>
{
    /// <summary>Throws NotFoundException when the profile has not been filled in yet.</summary>
    Task<HouseholdProfileDto> GetAsync(long userId, long meterId, CancellationToken ct = default);

    /// <summary>Creates the profile, or replaces all its fields.</summary>
    Task<HouseholdProfileDto> SaveAsync(long userId, long meterId, HouseholdProfileDto request, CancellationToken ct = default);
}
