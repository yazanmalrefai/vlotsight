namespace VoltSight.Core.Services;

/// <summary>The logged-in user of the current request, read from the JWT.</summary>
public interface ICurrentUserService
{
    /// <summary>The user id. Throws UnauthorizedException if nobody is logged in.</summary>
    long UserId { get; }
    bool IsAuthenticated { get; }
    string? Role { get; }
    /// <summary>The token's unique id (jti), used for logout.</summary>
    string? TokenId { get; }
    DateTimeOffset? TokenExpiresAt { get; }
}
