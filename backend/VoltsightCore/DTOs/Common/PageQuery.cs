using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Common;

/// <summary>Which page of a long list: ?page=1&amp;pageSize=50.</summary>
public class PageQuery
{
    [Range(1, 100_000)]
    public int Page { get; set; } = 1;

    [Range(1, 200)]
    public int PageSize { get; set; } = 50;
}
