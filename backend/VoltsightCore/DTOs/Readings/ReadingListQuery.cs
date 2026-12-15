using System.ComponentModel.DataAnnotations;
using VoltSight.Core.DTOs.Common;

namespace VoltSight.Core.DTOs.Readings;

/// <summary>Filter and page of the reading history.</summary>
public class ReadingListQuery : DateRangeQuery
{
    [Range(1, 100_000)]
    public int Page { get; set; } = 1;

    [Range(1, 200)]
    public int PageSize { get; set; } = 50;
}
