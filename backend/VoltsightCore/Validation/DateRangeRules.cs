using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.Common;
using VoltSight.Core.Exceptions;

namespace VoltSight.Core.Validation;

/// <summary>The rules for a period sent by the app.</summary>
public static class DateRangeRules
{
    public const int MinYear = 2000;
    public const int MaxYear = 2100;

    /// <summary>Throws BusinessRuleException when the period is backwards or outside 2000-2100.</summary>
    public static void EnsureValid(this DateRangeQuery period)
    {
        if (period.From > period.To)
            throw new BusinessRuleException("The 'from' date must not be after the 'to' date.", ErrorCodes.InvalidDateRange);

        if (period.From?.Year is < MinYear or > MaxYear || period.To?.Year is < MinYear or > MaxYear)
            throw new BusinessRuleException($"Dates must be between the years {MinYear} and {MaxYear}.", ErrorCodes.InvalidDateRange);
    }
}
