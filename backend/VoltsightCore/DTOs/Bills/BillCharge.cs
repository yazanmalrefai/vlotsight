namespace VoltSight.Core.DTOs.Bills;

/// <summary>An extra charge on the bill. Value is JD for FIXED and a percentage for PERCENT.</summary>
public record BillCharge(string Name, string ChargeType, decimal Value, decimal AmountJd);
