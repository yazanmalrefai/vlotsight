namespace VoltSight.Core.DTOs.Readings;

public record ReadingResponse(
    long ReadingId,
    decimal ReadingKwh,
    DateTimeOffset ReadingAt,
    string Source,
    bool IsReplacement);
