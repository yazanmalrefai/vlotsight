namespace VoltSight.Core.DTOs.Tariffs;

/// <summary>Cases is empty when there are structure errors: an incomplete tariff cannot be calculated.</summary>
public record TariffTestResult(
    bool Passed,
    IReadOnlyList<string> StructureErrors,
    IReadOnlyList<TariffTestCaseResult> Cases);
