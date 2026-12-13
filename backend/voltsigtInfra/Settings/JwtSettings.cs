using System.ComponentModel.DataAnnotations;

namespace VoltSight.Infrastructure.Settings;

/// <summary>Bound from the "Jwt" configuration section. The signing key lives in user secrets.</summary>
public class JwtSettings
{
    public const string SectionName = "Jwt";

    [Required]
    public string Issuer { get; set; } = null!;

    [Required]
    public string Audience { get; set; } = null!;

    /// <summary>HMAC-SHA256 secret; at least 32 characters (256 bits).</summary>
    [Required, MinLength(32)]
    public string SigningKey { get; set; } = null!;

    [Range(5, 1440)]
    public int AccessTokenMinutes { get; set; } = 60;

    [Range(5, 1440)]
    public int PasswordResetMinutes { get; set; } = 30;

    /// <summary>Reset tokens use their own audience so they can never be used to log in.</summary>
    public string PasswordResetAudience => Audience + "-password-reset";
}
