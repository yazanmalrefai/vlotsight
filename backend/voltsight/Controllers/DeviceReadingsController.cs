using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using VoltSight.Api.Extensions;
using VoltSight.Core.DTOs.DeviceReadings;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>
/// FR-09, FR-10: the meter simulator sends readings. It has no user token: the device key in the
/// X-Device-Key header says which meter the readings are for.
/// </summary>
[ApiController]
[AllowAnonymous]
[EnableRateLimiting(RateLimitingExtensions.DevicePolicy)]
[Route("api/device/readings")]
public class DeviceReadingsController(IReadingService readings) : ControllerBase
{
    /// <summary>1 to 500 readings, oldest first. All are saved, or none; an exact repeat is skipped.</summary>
    [HttpPost]
    [ProducesResponseType<DeviceReadingsResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    [ProducesResponseType(StatusCodes.Status429TooManyRequests)]
    public async Task<ActionResult<DeviceReadingsResult>> Add(
        [FromHeader(Name = RateLimitingExtensions.DeviceKeyHeader)] string? deviceKey,
        DeviceReadingsRequest request,
        CancellationToken ct) =>
        Ok(await readings.AddFromDeviceAsync(deviceKey, request, ct));
}
