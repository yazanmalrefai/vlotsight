using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>UC-10: the test cases for a test or an activation.</summary>
public class TariffTestRequest
{
    [MaxLength(200), NoNullItems]
    public List<TariffTestCase> Cases { get; set; } = [];
}
