using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-09: whether the meter simulator sends readings for one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/device")]
public class MeterDeviceController(IMeterDeviceService devices, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>WAITING, ONLINE or OFFLINE. A registered meter is connected by itself.</summary>
    [HttpGet]
    [ProducesResponseType<MeterDeviceStatusResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MeterDeviceStatusResponse>> Get(long meterId, CancellationToken ct) =>
        Ok(await devices.GetStatusAsync(currentUser.UserId, meterId, ct));
}
