using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Bills;

/// <summary>"What if I use X kWh in a month?"</summary>
public class CalculateBillRequest
{
    [Required, StringLength(30)]
    public string CategoryCode { get; set; } = null!;

    [Required, Range(typeof(decimal), "0", "1000000", ParseLimitsInInvariantCulture = true)]
    public decimal? Kwh { get; set; }

    /// <summary>Any day of the month to calculate. Default: today.</summary>
    public DateOnly? Date { get; set; }
}
