using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Api.Extensions;
using VoltSight.Core.DTOs.DeviceReadings;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>
/// FR-09, FR-10: the meter simulator. It has no user token and no key: it runs on the same computer as the API,
/// and calls from any other computer are refused.
/// </summary>
[ApiController]
[AllowAnonymous]
[LocalOnly]
[Route("api/device/meters")]
public class DeviceMetersController(IReadingService readings) : ControllerBase
{
    /// <summary>Every registered meter with its newest reading, so the simulator knows where to continue.</summary>
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<DeviceMeterResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<IReadOnlyList<DeviceMeterResponse>>> List(CancellationToken ct) =>
        Ok(await readings.ListDeviceMetersAsync(ct));

    /// <summary>1 to 500 readings, oldest first. All are saved, or none; an exact repeat is skipped.</summary>
    [HttpPost("{meterId:long}/readings")]
    [ProducesResponseType<DeviceReadingsResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<DeviceReadingsResult>> Add(long meterId, DeviceReadingsRequest request, CancellationToken ct) =>
        Ok(await readings.AddFromDeviceAsync(meterId, request, ct));
}
