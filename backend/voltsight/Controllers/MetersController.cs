using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-06 and FR-07: the logged-in user's meters.</summary>
[ApiController]
[Route("api/meters")]
public class MetersController(IMeterService meters, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-06: list my meters.</summary>
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<MeterResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<MeterResponse>>> List(CancellationToken ct) =>
        Ok(await meters.ListAsync(currentUser.UserId, ct));

    /// <summary>FR-06: one of my meters.</summary>
    [HttpGet("{meterId:long}")]
    [ProducesResponseType<MeterResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MeterResponse>> Get(long meterId, CancellationToken ct) =>
        Ok(await meters.GetAsync(currentUser.UserId, meterId, ct));

    /// <summary>FR-06 / FR-07: add a meter. A second subsidized meter is saved as non-subsidized.</summary>
    [HttpPost]
    [ProducesResponseType<MeterCreatedResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<MeterCreatedResponse>> Add(CreateMeterRequest request, CancellationToken ct)
    {
        var response = await meters.AddAsync(currentUser.UserId, request, ct);
        return CreatedAtAction(nameof(Get), new { meterId = response.Meter.MeterId }, response);
    }

    /// <summary>FR-06 / FR-07: edit a meter.</summary>
    [HttpPut("{meterId:long}")]
    [ProducesResponseType<MeterResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<MeterResponse>> Edit(long meterId, UpdateMeterRequest request, CancellationToken ct) =>
        Ok(await meters.EditAsync(currentUser.UserId, meterId, request, ct));

    /// <summary>FR-06: delete a meter and everything recorded for it.</summary>
    [HttpDelete("{meterId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long meterId, CancellationToken ct)
    {
        await meters.RemoveAsync(currentUser.UserId, meterId, ct);
        return NoContent();
    }
}
