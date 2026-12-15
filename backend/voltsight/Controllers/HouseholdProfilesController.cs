using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Meters;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-08: the household profile of one of my meters.</summary>
[ApiController]
[Route("api/meters/{meterId:long}/household-profile")]
public class HouseholdProfilesController(IHouseholdProfileService profiles, ICurrentUserService currentUser) : ControllerBase
{
    /// <summary>FR-08: view the profile. 404 until it is filled in.</summary>
    [HttpGet]
    [ProducesResponseType<HouseholdProfileDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<HouseholdProfileDto>> Get(long meterId, CancellationToken ct) =>
        Ok(await profiles.GetAsync(currentUser.UserId, meterId, ct));

    /// <summary>FR-08: create or replace the profile. Fields left out are cleared.</summary>
    [HttpPut]
    [ProducesResponseType<HouseholdProfileDto>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<HouseholdProfileDto>> Save(long meterId, HouseholdProfileDto request, CancellationToken ct) =>
        Ok(await profiles.SaveAsync(currentUser.UserId, meterId, request, ct));
}
