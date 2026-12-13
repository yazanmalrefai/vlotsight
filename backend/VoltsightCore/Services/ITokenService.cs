using VoltSight.Core.DTOs.Auth;
using VoltSight.Core.Entities;

namespace VoltSight.Core.Services;

/// <summary>Creates and reads signed tokens.</summary>
public interface ITokenService
{
    /// <summary>A login token (JWT) carrying the user's id, email and role.</summary>
    AccessToken CreateAccessToken(AppUser user);

    /// <summary>A short-lived token for the reset email. It stops working once the password changes.</summary>
    string CreatePasswordResetToken(AppUser user);

    /// <summary>Returns the token's data, or null if it is invalid, expired or not a reset token.</summary>
    Task<PasswordResetTokenData?> ReadPasswordResetTokenAsync(string token);

    /// <summary>A short fingerprint of a password hash, embedded in reset tokens.</summary>
    string GetPasswordStamp(string passwordHash);
}
