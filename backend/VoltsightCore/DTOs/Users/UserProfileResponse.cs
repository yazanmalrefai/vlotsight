namespace VoltSight.Core.DTOs.Users;

/// <summary>FR-04: the profile shown to the user. Never includes the password hash.</summary>
public record UserProfileResponse(
    long UserId,
    string FullName,
    string Email,
    string Mobile,
    string Language,
    string Role,
    DateTimeOffset ConsentAt);
