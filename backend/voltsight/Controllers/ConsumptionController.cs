using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.DTOs.Consumption;
using VoltSight.Core.Services;
using VoltSight.Core.Validation;

namespace VoltSight.Api.Controllers;

/// <summary>FR-12: the consumption of one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/consumption")]
public class ConsumptionController(IDailyConsumptionService consumption, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-12: kWh per day. Without dates: the current month.</summary>
    [HttpGet("daily")]
    [ProducesResponseType<IReadOnlyList<DailyConsumptionResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<DailyConsumptionResponse>>> Daily(long meterId, [FromQuery] DateRangeQuery period, CancellationToken ct) =>
        Ok(await consumption.GetDailyAsync(currentUser.UserId, meterId, period, ct));

    /// <summary>FR-12: kWh per month. Without a year: the current year.</summary>
    [HttpGet("monthly")]
    [ProducesResponseType<IReadOnlyList<MonthlyConsumptionResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<MonthlyConsumptionResponse>>> Monthly(
        long meterId, [FromQuery, Range(DateRangeRules.MinYear, DateRangeRules.MaxYear)] int? year, CancellationToken ct) =>
        Ok(await consumption.GetMonthlyAsync(currentUser.UserId, meterId, year, ct));
}
