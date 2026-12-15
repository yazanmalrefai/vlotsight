using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Users;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;
using VoltSight.Infrastructure.Services.Base;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-04 profile and language, password change, FR-05 account deletion.</summary>
public class UserService(
    IUserRepository repository,
    IUnitOfWork unitOfWork,
    IPasswordHasher passwordHasher,
    IRevokedTokenStore revokedTokens,
    ICurrentUserService currentUser)
    : BaseService<AppUser>(repository, unitOfWork), IUserService
{
    protected new IUserRepository Repository { get; } = repository;

    public async Task<UserProfileResponse> GetProfileAsync(long userId, CancellationToken ct = default) =>
        (await GetByIdAsync([userId], ct)).ToProfileResponse();

    public async Task<UserProfileResponse> UpdateProfileAsync(long userId, UpdateProfileRequest request, CancellationToken ct = default)
    {
        var user = await GetByIdAsync([userId], ct);

        user.FullName = request.FullName.Trim();
        user.Mobile = request.Mobile.Trim();
        user.Language = request.Language;   // FR-04: Arabic / English

        await UnitOfWork.SaveChangesAsync(ct);
        return user.ToProfileResponse();
    }

    public async Task ChangePasswordAsync(long userId, ChangePasswordRequest request, CancellationToken ct = default)
    {
        var user = await GetByIdAsync([userId], ct);

        if (!passwordHasher.Verify(request.CurrentPassword, user.PasswordHash))
            throw new BusinessRuleException("The current password is incorrect.", ErrorCodes.WrongPassword);

        user.PasswordHash = passwordHasher.Hash(request.NewPassword);
        await UnitOfWork.SaveChangesAsync(ct);
    }

    public async Task DeleteAccountAsync(long userId, DeleteAccountRequest request, CancellationToken ct = default)
    {
        var user = await GetByIdAsync([userId], ct);

        if (!passwordHasher.Verify(request.Password, user.PasswordHash))
            throw new BusinessRuleException("The password is incorrect.", ErrorCodes.WrongPassword);

        // FR-05 / NFR-04: ON DELETE CASCADE in the database removes the user's meters,
        // readings, bills, alerts, notifications and appliances in the same statement.
        Repository.Remove(user);
        await UnitOfWork.SaveChangesAsync(ct);

        // The token used for this request must stop working immediately.
        if (currentUser.TokenId is { } tokenId && currentUser.TokenExpiresAt is { } expiresAt)
            revokedTokens.Revoke(tokenId, expiresAt);
    }
}
