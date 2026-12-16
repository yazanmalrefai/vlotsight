using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Notifications;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-22: the phones that receive my push notifications.</summary>
[ApiController]
[Route("api/devices")]
public class DevicesController(IDeviceTokenService devices, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>Register this phone. Call it after login and when Firebase gives a new token.</summary>
    [HttpPut]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Register(RegisterDeviceRequest request, CancellationToken ct)
    {
        await devices.RegisterAsync(currentUser.UserId, request, ct);
        return NoContent();
    }

    /// <summary>Stop push on this phone. Call it before logout.</summary>
    [HttpDelete("{fcmToken}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> Unregister(string fcmToken, CancellationToken ct)
    {
        await devices.UnregisterAsync(currentUser.UserId, fcmToken, ct);
        return NoContent();
    }
}
