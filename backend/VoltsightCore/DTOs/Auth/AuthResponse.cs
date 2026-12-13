using VoltSight.Core.DTOs.Users;

namespace VoltSight.Core.DTOs.Auth;

/// <summary>Returned after register or login: the access token and the user's profile.</summary>
public record AuthResponse(string AccessToken, DateTimeOffset ExpiresAt, UserProfileResponse User);
