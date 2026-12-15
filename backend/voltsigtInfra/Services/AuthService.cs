using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Auth;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Repositories;
using VoltSight.Core.Repositories.Base;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Mappings;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-01, FR-02, FR-03 and UC-01: registration, login, logout and password reset.</summary>
public class AuthService(
    IUserRepository users,
    IUnitOfWork unitOfWork,
    IPasswordHasher passwordHasher,
    ITokenService tokenService,
    IRevokedTokenStore revokedTokens,
    ICurrentUserService currentUser,
    IEmailSender emailSender,
    TimeProvider clock) : IAuthService
{
    /// <summary>A valid BCrypt hash of a random value, used to keep login timing equal for unknown emails.</summary>
    private static readonly string DummyHash = BCrypt.Net.BCrypt.HashPassword(Guid.NewGuid().ToString(), 12);

    public async Task<AuthResponse> RegisterAsync(RegisterRequest request, CancellationToken ct = default)
    {
        // FR-02 / UC-01 alternative flow: consent refused → no account.
        if (!request.AcceptPrivacyNotice)
            throw new BusinessRuleException("You must accept the privacy notice to create an account.", ErrorCodes.ConsentRequired);

        var email = NormalizeEmail(request.Email);

        // UC-01 alternative flow: email already used.
        if (await users.EmailExistsAsync(email, ct))
            throw new ConflictException("An account with this email already exists.", ErrorCodes.EmailTaken);

        var user = new AppUser
        {
            FullName = request.FullName.Trim(),
            Email = email,
            Mobile = request.Mobile.Trim(),
            PasswordHash = passwordHasher.Hash(request.Password),
            Role = UserRoles.User,
            Language = request.Language,
            ConsentAt = clock.GetUtcNow(),   // FR-02: when consent was given
            IsActive = true,
        };

        await users.AddAsync(user, ct);
        await unitOfWork.SaveChangesAsync(ct);

        var token = tokenService.CreateAccessToken(user);
        return new AuthResponse(token.Token, token.ExpiresAt, user.ToProfileResponse());
    }

    public async Task<AuthResponse> LoginAsync(LoginRequest request, CancellationToken ct = default)
    {
        var user = await users.GetByEmailAsync(NormalizeEmail(request.Email), ct);

        // Always run one BCrypt check so unknown emails take as long as wrong passwords.
        var passwordOk = passwordHasher.Verify(request.Password, user?.PasswordHash ?? DummyHash);

        if (user is null || !passwordOk)
            throw new UnauthorizedException("Invalid email or password.", ErrorCodes.InvalidCredentials);

        if (!user.IsActive)
            throw new UnauthorizedException("This account is disabled.", ErrorCodes.AccountDisabled);

        var token = tokenService.CreateAccessToken(user);
        return new AuthResponse(token.Token, token.ExpiresAt, user.ToProfileResponse());
    }

    public void Logout()
    {
        if (currentUser.TokenId is { } tokenId && currentUser.TokenExpiresAt is { } expiresAt)
            revokedTokens.Revoke(tokenId, expiresAt);
    }

    public async Task ForgotPasswordAsync(ForgotPasswordRequest request, CancellationToken ct = default)
    {
        var user = await users.GetByEmailAsync(NormalizeEmail(request.Email), ct);

        // Same response whether or not the email exists, so accounts cannot be discovered.
        if (user is null || !user.IsActive)
            return;

        var resetToken = tokenService.CreatePasswordResetToken(user);
        await emailSender.SendAsync(
            user.Email,
            "VoltSight password reset",
            $"Use this code in the VoltSight app to set a new password:\n\n{resetToken}\n\n" +
            "If you did not ask for this, ignore this email.",
            ct);
    }

    public async Task ResetPasswordAsync(ResetPasswordRequest request, CancellationToken ct = default)
    {
        const string invalid = "The reset code is invalid or has expired.";

        var data = await tokenService.ReadPasswordResetTokenAsync(request.Token)
            ?? throw new BusinessRuleException(invalid, ErrorCodes.InvalidResetCode);

        var user = await users.GetByIdAsync([data.UserId], ct);

        // The stamp no longer matches once the password has changed, so each code works only once.
        if (user is null || !user.IsActive || tokenService.GetPasswordStamp(user.PasswordHash) != data.PasswordStamp)
            throw new BusinessRuleException(invalid, ErrorCodes.InvalidResetCode);

        user.PasswordHash = passwordHasher.Hash(request.NewPassword);
        await unitOfWork.SaveChangesAsync(ct);
    }

    private static string NormalizeEmail(string email) => email.Trim().ToLowerInvariant();
}
