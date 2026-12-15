using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Tariffs;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-24, UC-10: tariff versions. Administrators only.</summary>
[ApiController]
[Authorize(Roles = UserRoles.Admin)]
[Route("api/admin/tariffs")]
[ProducesResponseType(StatusCodes.Status403Forbidden)]
public class AdminTariffsController(ITariffVersionService tariffs) : ControllerBase
{
    /// <summary>All versions, newest first.</summary>
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<TariffListItemResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<TariffListItemResponse>>> List(CancellationToken ct) =>
        Ok(await tariffs.ListAsync(ct));

    /// <summary>One version with its tiers, deductions and charges.</summary>
    [HttpGet("{versionId:long}")]
    [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<TariffVersionResponse>> Get(long versionId, CancellationToken ct) =>
        Ok(await tariffs.GetAsync(versionId, ct));

    /// <summary>FR-24: add a draft.</summary>
    [HttpPost]
    [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<TariffVersionResponse>> Add(TariffVersionRequest request, CancellationToken ct)
    {
        var version = await tariffs.AddAsync(request, ct);
        return CreatedAtAction(nameof(Get), new { versionId = version.VersionId }, version);
    }

    /// <summary>Replace a draft.</summary>
    [HttpPut("{versionId:long}")]
    [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<TariffVersionResponse>> Edit(long versionId, TariffVersionRequest request, CancellationToken ct) =>
        Ok(await tariffs.EditAsync(versionId, request, ct));

    /// <summary>Delete a draft.</summary>
    [HttpDelete("{versionId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Delete(long versionId, CancellationToken ct)
    {
        await tariffs.RemoveAsync(versionId, ct);
        return NoContent();
    }

    /// <summary>UC-10, step 3: check the structure and the test cases. Without a body, only the structure is checked.</summary>
    [HttpPost("{versionId:long}/test")]
    [ProducesResponseType<TariffTestResult>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<TariffTestResult>> Test(
        long versionId, [FromBody(EmptyBodyBehavior = EmptyBodyBehavior.Allow)] TariffTestRequest? request, CancellationToken ct) =>
        Ok(await tariffs.TestAsync(versionId, request ?? new TariffTestRequest(), ct));

    /// <summary>UC-10, step 4: run the test cases and publish the draft if all of them pass.</summary>
    [HttpPost("{versionId:long}/activate")]
    [ProducesResponseType<TariffVersionResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<TariffVersionResponse>> Activate(
        long versionId, [FromBody(EmptyBodyBehavior = EmptyBodyBehavior.Allow)] TariffTestRequest? request, CancellationToken ct) =>
        Ok(await tariffs.ActivateAsync(versionId, request ?? new TariffTestRequest(), ct));
}
