using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-09: connect one of my meters to the meter simulator.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/device")]
public class MeterDeviceController(IMeterDeviceService devices, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>Whether the simulator sends readings: NOT_CONNECTED, WAITING, ONLINE or OFFLINE.</summary>
    [HttpGet]
    [ProducesResponseType<MeterDeviceStatusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MeterDeviceStatusResponse>> Get(long meterId, CancellationToken ct) =>
        Ok(await devices.GetStatusAsync(currentUser.UserId, meterId, ct));

    /// <summary>Create a device key, or replace the old one. The key is shown only in this answer.</summary>
    [HttpPost("key")]
    [ProducesResponseType<DeviceKeyResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<DeviceKeyResponse>> CreateKey(long meterId, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await devices.CreateKeyAsync(currentUser.UserId, meterId, ct));

    /// <summary>Disconnect the simulator: the key stops working. Saved readings stay.</summary>
    [HttpDelete]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Disconnect(long meterId, CancellationToken ct)
    {
        await devices.DisconnectAsync(currentUser.UserId, meterId, ct);
        return NoContent();
    }
}
