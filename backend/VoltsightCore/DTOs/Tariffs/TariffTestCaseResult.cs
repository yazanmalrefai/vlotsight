namespace VoltSight.Core.DTOs.Tariffs;

public record TariffTestCaseResult(string CategoryCode, decimal Kwh, decimal ExpectedJd, decimal ActualJd, bool Passed);
