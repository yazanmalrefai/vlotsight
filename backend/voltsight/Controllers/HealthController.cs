using Microsoft.AspNetCore.Mvc;
using VoltSight.Core.Constants;
using VoltSight.Core.Services;

namespace VoltSight.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Microsoft.AspNetCore.Authorization.AllowAnonymous]
public class HealthController(ISubscriberCategoryService categories) : ControllerBase
{
    /// <summary>Checks the database connection and that the seed categories exist.</summary>
    [HttpGet("db")]
    public async Task<IActionResult> Database(CancellationToken ct)
    {
        var list = await categories.GetAllAsync(ct);
        return Ok(new
        {
            status = "connected",
            categories = list.Select(c => c.CategoryCode),
            hasSubsidized = list.Any(c => c.CategoryCode == SubscriberCategories.Subsidized),
        });
    }
}
