using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Forecasts;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-19: the forecast of one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/forecast")]
public class ForecastController(IForecastService forecasts, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-19: the expected kWh and bill at the end of this month, with a low and a high value.</summary>
    [HttpGet]
    [ProducesResponseType<ForecastResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity)]
    public async Task<ActionResult<ForecastResponse>> Get(long meterId, CancellationToken ct) =>
        Ok(await forecasts.GetAsync(currentUser.UserId, meterId, ct));
}
