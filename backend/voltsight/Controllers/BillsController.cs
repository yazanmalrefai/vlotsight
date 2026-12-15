using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Bills;
using VoltSight.Core.Services;
using VoltSight.Core.Validation;

namespace VoltSight.Api.Controllers;

/// <summary>FR-13 to FR-16: the estimated bills of my meters.</summary>
[ApiController]
[Route("api")]
public class BillsController(IBillEstimateService bills, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-13: the bill of the current month until today.</summary>
    [HttpGet("meters/{meterId:long}/bill/current")]
    [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<BillEstimateResponse>> Current(long meterId, CancellationToken ct) =>
        Ok(await bills.GetCurrentAsync(currentUser.UserId, meterId, ct));

    /// <summary>The bill history, newest first. Without a year: the current year.</summary>
    [HttpGet("meters/{meterId:long}/bills")]
    [ProducesResponseType<IReadOnlyList<BillListItemResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<BillListItemResponse>>> List(
        long meterId, [FromQuery, Range(DateRangeRules.MinYear, DateRangeRules.MaxYear)] int? year, CancellationToken ct) =>
        Ok(await bills.ListAsync(currentUser.UserId, meterId, year, ct));

    /// <summary>FR-15: one saved bill with its tiers.</summary>
    [HttpGet("bills/{billId:long}")]
    [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<BillEstimateResponse>> Get(long billId, CancellationToken ct) =>
        Ok(await bills.GetAsync(currentUser.UserId, billId, ct));

    /// <summary>Calculate a bill for any kWh, without saving it.</summary>
    [HttpPost("bills/calculate")]
    [ProducesResponseType<BillEstimateResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<BillEstimateResponse>> Calculate(CalculateBillRequest request, CancellationToken ct) =>
        Ok(await bills.CalculateAsync(request, ct));
}
