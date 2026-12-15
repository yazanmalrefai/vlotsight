using System.ComponentModel.DataAnnotations;
using VoltSight.Core.Validation;

namespace VoltSight.Core.DTOs.Forecasts;

/// <summary>FR-26: registers a model version. Name is the folder with its files.</summary>
public class ModelVersionRequest
{
    [Required, StringLength(150)]
    [RegularExpression(ValidationPatterns.ModelName, ErrorMessage = ValidationPatterns.ModelNameMessage)]
    public string Name { get; set; } = "";

    [Required, StringLength(100)]
    public string Algorithm { get; set; } = "";

    [StringLength(2000)]
    public string? TrainingDataset { get; set; }

    public DateTimeOffset? TrainedAt { get; set; }

    /// <summary>Average error of the bill in JD, from the model's test.</summary>
    [Range(0, 999_999)]
    public decimal? MaeJd { get; set; }
}
