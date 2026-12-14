using System.Security.Claims;
using Microsoft.AspNetCore.Http;
using Microsoft.IdentityModel.JsonWebTokens;
using VoltSight.Core.Exceptions;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>Reads the logged-in user's claims from the current HTTP request.</summary>
public class CurrentUserService(IHttpContextAccessor httpContextAccessor) : ICurrentUserService
{
    private ClaimsPrincipal? Principal => httpContextAccessor.HttpContext?.User;

    public bool IsAuthenticated => Principal?.Identity?.IsAuthenticated == true;

    public long UserId =>
        long.TryParse(Principal?.FindFirstValue(JwtRegisteredClaimNames.Sub), out var id)
            ? id
            : throw new UnauthorizedException("You must be logged in.");

    public string? Role => Principal?.FindFirstValue("role");

    public string? TokenId => Principal?.FindFirstValue(JwtRegisteredClaimNames.Jti);

    public DateTimeOffset? TokenExpiresAt =>
        long.TryParse(Principal?.FindFirstValue(JwtRegisteredClaimNames.Exp), out var seconds)
            ? DateTimeOffset.FromUnixTimeSeconds(seconds)
            : null;
}
