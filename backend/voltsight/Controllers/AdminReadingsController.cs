using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Readings;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>Administrators correct the readings of any meter, e.g. when the meter simulator sent a wrong number.</summary>
[ApiController]
[Authorize(Roles = UserRoles.Admin)]
[Route("api/admin/meters/{meterId:long}/readings")]
public class AdminReadingsController(IReadingService readings) : ControllerBase
{
    /// <summary>FR-10: add a reading. A lower number is refused unless isReplacement is true.</summary>
    [HttpPost]
    [ProducesResponseType<ReadingResult>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ReadingResult>> Add(long meterId, AddReadingRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await readings.AddAsAdminAsync(meterId, request, ct));

    /// <summary>Delete a wrong reading.</summary>
    [HttpDelete("{readingId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long meterId, long readingId, CancellationToken ct)
    {
        await readings.RemoveAsAdminAsync(meterId, readingId, ct);
        return NoContent();
    }
}
