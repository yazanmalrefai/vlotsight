using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Users;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-04 and FR-05: the logged-in user's own account.</summary>
[ApiController]
[Route("api/users/me")]
public class UsersController(IUserService userService, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-04: view my profile.</summary>
    [HttpGet]
    [ProducesResponseType<UserProfileResponse>(StatusCodes.Status200OK)]
    public async Task<ActionResult<UserProfileResponse>> Get(CancellationToken ct) =>
        Ok(await userService.GetProfileAsync(currentUser.UserId, ct));

    /// <summary>FR-04: edit my name, mobile and language.</summary>
    [HttpPut]
    [ProducesResponseType<UserProfileResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<UserProfileResponse>> Update(UpdateProfileRequest request, CancellationToken ct) =>
        Ok(await userService.UpdateProfileAsync(currentUser.UserId, request, ct));

    /// <summary>Change my password (current password required).</summary>
    [HttpPost("change-password")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ChangePassword(ChangePasswordRequest request, CancellationToken ct)
    {
        await userService.ChangePasswordAsync(currentUser.UserId, request, ct);
        return NoContent();
    }

    /// <summary>FR-05: delete my account and all its data (password required).</summary>
    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Delete(DeleteAccountRequest request, CancellationToken ct)
    {
        await userService.DeleteAccountAsync(currentUser.UserId, request, ct);
        return NoContent();
    }
}
