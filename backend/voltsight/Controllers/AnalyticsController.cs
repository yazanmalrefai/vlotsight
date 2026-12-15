using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Analytics;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-17 and FR-18: charts and comparisons of one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/analytics")]
public class AnalyticsController(IAnalyticsService analytics, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-17: kWh and cost per day, month or year.</summary>
    [HttpGet("chart")]
    [ProducesResponseType<ChartResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ChartResponse>> Chart(long meterId, [FromQuery] ChartQuery query, CancellationToken ct) =>
        Ok(await analytics.GetChartAsync(currentUser.UserId, meterId, query, ct));

    /// <summary>FR-18: compare two periods. Without parameters: this month and last month.</summary>
    [HttpGet("compare")]
    [ProducesResponseType<ComparisonResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity)]
    public async Task<ActionResult<ComparisonResponse>> Compare(long meterId, [FromQuery] ComparisonQuery query, CancellationToken ct) =>
        Ok(await analytics.CompareAsync(currentUser.UserId, meterId, query, ct));
}
