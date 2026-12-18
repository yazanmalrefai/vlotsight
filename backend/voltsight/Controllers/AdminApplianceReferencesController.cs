using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-25: the reference appliances. Administrators only.</summary>
[ApiController]
[Authorize(Roles = UserRoles.Admin)]
[Route("api/admin/appliance-references")]
[ProducesResponseType(StatusCodes.Status403Forbidden)]
public class AdminApplianceReferencesController(IApplianceReferenceService references) : ControllerBase
{
    /// <summary>All reference appliances, ordered by type, brand and model.</summary>
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<ApplianceReferenceResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ApplianceReferenceResponse>>> List(CancellationToken ct) =>
        Ok(await references.ListAsync(null, ct));

    /// <summary>FR-25: add a reference appliance.</summary>
    [HttpPost]
    [ProducesResponseType<ApplianceReferenceResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ApplianceReferenceResponse>> Add(ApplianceReferenceRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await references.AddAsync(request, ct));

    /// <summary>FR-25: change a reference appliance. Send all fields.</summary>
    [HttpPut("{refId:long}")]
    [ProducesResponseType<ApplianceReferenceResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ApplianceReferenceResponse>> Update(long refId, ApplianceReferenceRequest request, CancellationToken ct) =>
        Ok(await references.ChangeAsync(refId, request, ct));

    /// <summary>FR-25: delete a reference appliance. User appliances keep their own power.</summary>
    [HttpDelete("{refId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long refId, CancellationToken ct)
    {
        await references.RemoveAsync(refId, ct);
        return NoContent();
    }
}
