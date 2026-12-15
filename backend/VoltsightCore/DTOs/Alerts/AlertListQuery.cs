using VoltSight.Core.DTOs.Common;

namespace VoltSight.Core.DTOs.Alerts;

/// <summary>Filter and page of the alert history.</summary>
public class AlertListQuery : PageQuery
{
    /// <summary>Only the alerts of this meter. Without it: of all my meters.</summary>
    public long? MeterId { get; set; }
}
