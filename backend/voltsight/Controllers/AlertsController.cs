using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>UC-08: the alerts of my meters.</summary>
[ApiController]
[Route("api/alerts")]
public class AlertsController(IAlertService alerts, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>The alert history, newest first.</summary>
    [HttpGet]
    [ProducesResponseType<PagedResponse<AlertResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<PagedResponse<AlertResponse>>> List([FromQuery] AlertListQuery query, CancellationToken ct) =>
        Ok(await alerts.ListAsync(currentUser.UserId, query, ct));
}
