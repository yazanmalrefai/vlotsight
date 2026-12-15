namespace VoltSight.Core.DTOs.Meters;

public class CreateMeterRequest : MeterRequest
{
    /// <summary>True for a demo meter that can generate readings (FR-11). Cannot be changed later.</summary>
    public bool IsSimulated { get; set; }
}
