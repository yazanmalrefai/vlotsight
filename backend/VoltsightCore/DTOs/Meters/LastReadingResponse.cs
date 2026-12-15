namespace VoltSight.Core.DTOs.Meters;

public record LastReadingResponse(long ReadingId, decimal ReadingKwh, DateTimeOffset ReadingAt);
