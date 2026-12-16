using System.ComponentModel.DataAnnotations;

namespace VoltSight.Core.DTOs.Alerts;

/// <summary>FR-20: change a rule. The type of a rule cannot change.</summary>
public class AlertRuleRequest
{
    /// <summary>kWh or JD, depending on the type; saved with 3 decimals. Not needed for ABOVE_FORECAST.</summary>
    [Range(typeof(decimal), "0", "99999999.999", ParseLimitsInInvariantCulture = true)]
    public decimal? ThresholdValue { get; set; }

    /// <summary>False pauses the rule.</summary>
    public bool IsActive { get; set; } = true;
}
