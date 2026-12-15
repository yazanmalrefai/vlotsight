namespace VoltSight.Core.DTOs.Lookups;

public record CategoryResponse(
    string CategoryCode,
    string NameEn,
    string NameAr,
    bool HasFixedDeduction,
    bool ApplyCeiling);
