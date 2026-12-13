namespace VoltSight.Core.Entities;

public class HouseholdProfile
{
    public long MeterId { get; set; }
    public int? Occupants { get; set; }
    public decimal? AreaM2 { get; set; }
    public bool? HasAc { get; set; }
    public string? WaterHeaterType { get; set; }
    public string? HeatingType { get; set; }

    public Meter Meter { get; set; } = null!;
}
