namespace VoltSight.Core.Entities;

public class ModelVersion
{
    public long ModelId { get; set; }
    public string Name { get; set; } = null!;
    public string Algorithm { get; set; } = null!;
    public string? TrainingDataset { get; set; }
    public DateTimeOffset? TrainedAt { get; set; }
    public decimal? MaeJd { get; set; }
    public bool IsActive { get; set; }
}
