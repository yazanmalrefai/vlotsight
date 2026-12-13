namespace VoltSight.Core.DTOs.Auth;

/// <summary>A signed JWT and the moment it expires.</summary>
public record AccessToken(string Token, DateTimeOffset ExpiresAt);
