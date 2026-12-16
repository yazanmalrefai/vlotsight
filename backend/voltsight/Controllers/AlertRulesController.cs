using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Alerts;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-20 and FR-21: what I want to be warned about.</summary>
[ApiController]
[Route("api")]
public class AlertRulesController(IAlertRuleService rules, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>The alert rules of one of my meters.</summary>
    [HttpGet("meters/{meterId:long}/alert-rules")]
    [ProducesResponseType<IReadOnlyList<AlertRuleResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<AlertRuleResponse>>> List(long meterId, CancellationToken ct) =>
        Ok(await rules.ListAsync(currentUser.UserId, meterId, ct));

    /// <summary>FR-20 / FR-21: add a rule. A meter has at most one rule of each type.</summary>
    [HttpPost("meters/{meterId:long}/alert-rules")]
    [ProducesResponseType<AlertRuleResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<AlertRuleResponse>> Add(long meterId, CreateAlertRuleRequest request, CancellationToken ct) =>
        StatusCode(StatusCodes.Status201Created, await rules.AddAsync(currentUser.UserId, meterId, request, ct));

    /// <summary>Change the limit of a rule, or pause it with isActive = false.</summary>
    [HttpPut("alert-rules/{ruleId:long}")]
    [ProducesResponseType<AlertRuleResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<AlertRuleResponse>> Update(long ruleId, AlertRuleRequest request, CancellationToken ct) =>
        Ok(await rules.ChangeAsync(currentUser.UserId, ruleId, request, ct));

    /// <summary>Delete a rule with its alerts and notifications.</summary>
    [HttpDelete("alert-rules/{ruleId:long}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Delete(long ruleId, CancellationToken ct)
    {
        await rules.RemoveAsync(currentUser.UserId, ruleId, ct);
        return NoContent();
    }
}
