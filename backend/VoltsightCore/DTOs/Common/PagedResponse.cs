namespace VoltSight.Core.DTOs.Common;

/// <summary>One page of a long list, plus the size of the whole list.</summary>
public record PagedResponse<T>(IReadOnlyList<T> Items, int Page, int PageSize, int TotalCount);
