using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using VoltSight.Core.DTOs.Auth;
using VoltSight.Core.Entities;
using VoltSight.Core.Services;
using VoltSight.Infrastructure.Settings;

namespace VoltSight.Infrastructure.Services;

/// <summary>Creates and validates HMAC-SHA256 signed JWTs.</summary>
public class JwtTokenService(IOptions<JwtSettings> options, TimeProvider clock) : ITokenService
{
    private const string PurposeClaim = "purpose";
    private const string PasswordResetPurpose = "password_reset";
    private const string PasswordStampClaim = "pws";

    private readonly JwtSettings _settings = options.Value;
    private readonly JsonWebTokenHandler _handler = new();

    private SymmetricSecurityKey SigningKey => new(Encoding.UTF8.GetBytes(_settings.SigningKey));

    public AccessToken CreateAccessToken(AppUser user)
    {
        var now = clock.GetUtcNow();
        var expires = now.AddMinutes(_settings.AccessTokenMinutes);

        var token = _handler.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = _settings.Issuer,
            Audience = _settings.Audience,
            IssuedAt = now.UtcDateTime,
            NotBefore = now.UtcDateTime,
            Expires = expires.UtcDateTime,
            SigningCredentials = new SigningCredentials(SigningKey, SecurityAlgorithms.HmacSha256),
            Subject = new ClaimsIdentity(
            [
                new Claim(JwtRegisteredClaimNames.Sub, user.UserId.ToString()),
                new Claim(JwtRegisteredClaimNames.Email, user.Email),
                new Claim(JwtRegisteredClaimNames.Name, user.FullName),
                new Claim("role", user.Role),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString("N")),
            ]),
        });

        return new AccessToken(token, expires);
    }

    public string CreatePasswordResetToken(AppUser user)
    {
        var now = clock.GetUtcNow();
        return _handler.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = _settings.Issuer,
            Audience = _settings.PasswordResetAudience,
            IssuedAt = now.UtcDateTime,
            NotBefore = now.UtcDateTime,
            Expires = now.AddMinutes(_settings.PasswordResetMinutes).UtcDateTime,
            SigningCredentials = new SigningCredentials(SigningKey, SecurityAlgorithms.HmacSha256),
            Subject = new ClaimsIdentity(
            [
                new Claim(JwtRegisteredClaimNames.Sub, user.UserId.ToString()),
                new Claim(PurposeClaim, PasswordResetPurpose),
                new Claim(PasswordStampClaim, GetPasswordStamp(user.PasswordHash)),
            ]),
        });
    }

    public async Task<PasswordResetTokenData?> ReadPasswordResetTokenAsync(string token)
    {
        var result = await _handler.ValidateTokenAsync(token, new TokenValidationParameters
        {
            ValidIssuer = _settings.Issuer,
            ValidAudience = _settings.PasswordResetAudience,
            IssuerSigningKey = SigningKey,
            ValidAlgorithms = [SecurityAlgorithms.HmacSha256],
            ClockSkew = TimeSpan.FromSeconds(30),
            LifetimeValidator = (notBefore, expires, _, _) =>
                expires is not null && clock.GetUtcNow().UtcDateTime < expires.Value.AddSeconds(30),
        });

        if (!result.IsValid
            || !result.Claims.TryGetValue(PurposeClaim, out var purpose) || purpose as string != PasswordResetPurpose
            || !result.Claims.TryGetValue(JwtRegisteredClaimNames.Sub, out var sub) || !long.TryParse(sub as string, out var userId)
            || !result.Claims.TryGetValue(PasswordStampClaim, out var stamp) || stamp is not string passwordStamp)
        {
            return null;
        }

        return new PasswordResetTokenData(userId, passwordStamp);
    }

    public string GetPasswordStamp(string passwordHash) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(passwordHash)))[..16];
}
