namespace VoltSight.Core.DTOs.Auth;

/// <summary>What a valid password-reset token proves: which user, and which password it was issued for.</summary>
public record PasswordResetTokenData(long UserId, string PasswordStamp);
