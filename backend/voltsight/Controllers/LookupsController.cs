using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.DTOs.Appliances;
using VoltSight.Core.DTOs.Lookups;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

/// <summary>FR-06 and FR-23: the lists behind the dropdowns of the "add meter" and "add appliance" screens.</summary>
[ApiController]
[Route("api/lookups")]
public class LookupsController(
    IGovernorateService governorates,
    IDistributionCompanyService companies,
    ISubscriberCategoryService categories,
    IApplianceReferenceService applianceReferences) : ControllerBase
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

    /// <summary>FR-23: typical appliance models to compare with, of one type (?type=AIR_CONDITIONER) or of all.</summary>
    [HttpGet("appliance-references")]
    [ProducesResponseType<IReadOnlyList<ApplianceReferenceResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<IReadOnlyList<ApplianceReferenceResponse>>> ApplianceReferences(
        [FromQuery] ApplianceReferenceQuery query, CancellationToken ct) =>
        Ok(await applianceReferences.ListAsync(query.Type, ct));
}
