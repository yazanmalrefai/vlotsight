using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Dashboard;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>The home screen of one of my meters, in one call.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/dashboard")]
public class DashboardController(IDashboardService dashboard, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>Today, this month with the bill, the next tier, the forecast, last month and unread notifications.</summary>
    [HttpGet]
    [ProducesResponseType<DashboardResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<DashboardResponse>> Get(long meterId, CancellationToken ct) =>
        Ok(await dashboard.GetAsync(currentUser.UserId, meterId, ct));
}
