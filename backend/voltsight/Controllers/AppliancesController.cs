using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-23 (optional): my appliances, their estimated use and the comparison with a reference model.</summary>
[ApiController]
[Route("api")]
public class AppliancesController(IApplianceService appliances, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>The appliances of one of my meters.</summary>
    [HttpGet("meters/{meterId:long}/appliances")]
    [ProducesResponseType<IReadOnlyList<ApplianceResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<ApplianceResponse>>> List(long meterId, CancellationToken ct) =>
        Ok(await appliances.ListAsync(currentUser.UserId, meterId, ct));

    /// <summary>FR-23: add an appliance. Without ratedPowerW, the reference model's power is used.</summary>
    [HttpPost("meters/{meterId:long}/appliances")]
    [ProducesResponseType<ApplianceResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ApplianceResponse>> Add(long meterId, ApplianceRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await appliances.AddAsync(currentUser.UserId, meterId, request, ct));

    /// <summary>Change an appliance. Send all fields.</summary>
    [HttpPut("appliances/{applianceId:long}")]
    [ProducesResponseType<ApplianceResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ApplianceResponse>> Update(long applianceId, ApplianceRequest request, CancellationToken ct) =>
        Ok(await appliances.ChangeAsync(currentUser.UserId, applianceId, request, ct));

    /// <summary>Delete an appliance.</summary>
    [HttpDelete("appliances/{applianceId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long applianceId, CancellationToken ct)
    {
        await appliances.RemoveAsync(currentUser.UserId, applianceId, ct);
        return NoContent();
    }
}
