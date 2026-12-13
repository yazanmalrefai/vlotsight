using VoltSight.Core.DTOs.Users;
using VoltSight.Core.Entities;
using VoltSight.Core.Services.Base;

namespace VoltSight.Core.Services;

/// <summary>Business operations for <see cref="AppUser"/>: FR-04 profile and FR-05 account deletion.</summary>
public interface IUserService : IBaseService<AppUser>
{
    Task<UserProfileResponse> GetProfileAsync(long userId, CancellationToken ct = default);
    Task<UserProfileResponse> UpdateProfileAsync(long userId, UpdateProfileRequest request, CancellationToken ct = default);
    Task ChangePasswordAsync(long userId, ChangePasswordRequest request, CancellationToken ct = default);
    Task DeleteAccountAsync(long userId, DeleteAccountRequest request, CancellationToken ct = default);
}
