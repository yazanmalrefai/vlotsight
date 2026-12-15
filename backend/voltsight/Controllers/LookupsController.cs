using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-06: the lists behind the dropdowns of the "add meter" screen.</summary>
[ApiController]
[Route("api/lookups")]
public class LookupsController(
    IGovernorateService governorates,
    IDistributionCompanyService companies,
    ISubscriberCategoryService categories) : ControllerBase
{
    /// <summary>The 12 governorates of Jordan.</summary>
    [HttpGet("governorates")]
    [ProducesResponseType<IReadOnlyList<GovernorateResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<GovernorateResponse>>> Governorates(CancellationToken ct) =>
        Ok(await governorates.ListForLookupAsync(ct));

    /// <summary>The electricity distribution companies.</summary>
    [HttpGet("companies")]
    [ProducesResponseType<IReadOnlyList<CompanyResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<CompanyResponse>>> Companies(CancellationToken ct) =>
        Ok(await companies.ListForLookupAsync(ct));

    /// <summary>The subscriber categories (subsidized, non-subsidized, service meter).</summary>
    [HttpGet("categories")]
    [ProducesResponseType<IReadOnlyList<CategoryResponse>>(StatusCodes.Status200OK)]
    public async Task<ActionResult<IReadOnlyList<CategoryResponse>>> Categories(CancellationToken ct) =>
        Ok(await categories.ListForLookupAsync(ct));
}
