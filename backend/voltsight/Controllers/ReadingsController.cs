using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-09, FR-10, FR-11: the readings of one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/readings")]
public class ReadingsController(IReadingService readings, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-09: the reading history, newest first.</summary>
    [HttpGet]
    [ProducesResponseType<PagedResponse<ReadingResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<PagedResponse<ReadingResponse>>> List(long meterId, [FromQuery] ReadingListQuery query, CancellationToken ct) =>
        Ok(await readings.ListAsync(currentUser.UserId, meterId, query, ct));

    /// <summary>FR-09 / FR-10: add a reading. A lower number is refused unless isReplacement is true.</summary>
    [HttpPost]
    [ProducesResponseType<ReadingResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ReadingResult>> Add(long meterId, AddReadingRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await readings.AddAsync(currentUser.UserId, meterId, request, ct));

    /// <summary>Delete a reading entered by mistake.</summary>
    [HttpDelete("{readingId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long meterId, long readingId, CancellationToken ct)
    {
        await readings.RemoveAsync(currentUser.UserId, meterId, readingId, ct);
        return NoContent();
    }

    /// <summary>FR-11: generate daily readings for a demo meter.</summary>
    [HttpPost("simulate")]
    [ProducesResponseType<SimulationResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<SimulationResult>> Simulate(long meterId, SimulateReadingsRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await readings.SimulateAsync(currentUser.UserId, meterId, request, ct));
}
