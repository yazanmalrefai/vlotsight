using VoltSight.Core.DTOs.Lookups;

namespace VoltSight.Core.DTOs.Meters;

/// <summary>A meter as shown to its owner. LastReading is null until the first reading.</summary>
public record MeterResponse(
    long MeterId,
    string MeterNumber,
    string? Nickname,
    string CategoryCode,
    CompanyResponse Company,
    GovernorateResponse Governorate,
    bool IsSimulated,
    bool HasHouseholdProfile,
    LastReadingResponse? LastReading);
