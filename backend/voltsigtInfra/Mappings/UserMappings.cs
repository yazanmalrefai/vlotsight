using VoltSight.Core.DTOs.Users;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Converts AppUser entities to response DTOs (keeps the password hash out of responses).</summary>
public static class UserMappings
{
    public static UserProfileResponse ToProfileResponse(this AppUser user) => new(
        user.UserId,
        user.FullName,
        user.Email,
        user.Mobile,
        user.Language,
        user.Role,
        user.ConsentAt);
}
