using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-26: forecast model versions. Administrators only.</summary>
[ApiController]
[Authorize(Roles = UserRoles.Admin)]
[Route("api/admin/models")]
[ProducesResponseType(StatusCodes.Status403Forbidden)]
public class AdminModelsController(IModelVersionService models) : ControllerBase
{
    /// <summary>All versions, newest first.</summary>
    [HttpGet]
    [ProducesResponseType<IReadOnlyList<ModelVersionResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<ModelVersionResponse>>> List(CancellationToken ct) =>
        Ok(await models.ListAsync(ct));

    /// <summary>FR-26: register a version. It is not active yet.</summary>
    [HttpPost]
    [ProducesResponseType<ModelVersionResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ModelVersionResponse>> Add(ModelVersionRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await models.AddAsync(request, ct));

    /// <summary>FR-26: make this version the only active one.</summary>
    [HttpPost("{modelId:long}/activate")]
    [ProducesResponseType<ModelVersionResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<ModelVersionResponse>> Activate(long modelId, CancellationToken ct) =>
        Ok(await models.ActivateAsync(modelId, ct));
}
