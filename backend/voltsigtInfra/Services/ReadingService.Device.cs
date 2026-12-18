using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.DeviceReadings;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-09 and FR-10: the readings sent by the meter simulator.</summary>
public partial class ReadingService
{
    public async Task<DeviceReadingsResult> AddFromDeviceAsync(string? deviceKey, DeviceReadingsRequest request, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(deviceKey))
            throw InvalidDeviceKey();
        var hash = DeviceKeys.Hash(deviceKey);
        var device = await devices.GetByKeyHashAsync(hash, ct) ?? throw InvalidDeviceKey();

        int accepted = 0, skipped = 0;
        Reading newest = null!;
        var (_, alerts) = await ChangeReadingsAsync(device.Meter.UserId, device.MeterId, async all =>
        {
            // The meter is locked now. Check the key again: it may have been replaced or removed in the meantime.
            var current = await devices.GetByKeyHashAsync(hash, ct) ?? throw InvalidDeviceKey();

            for (var i = 0; i < request.Readings!.Count; i++)
            {
                try
                {
                    var reading = Receive(device.MeterId, request.Readings[i], all);
                    if (reading is null)
                    {
                        skipped++;
                        continue;
                    }
                    await Repository.AddAsync(reading, ct);
                    accepted++;
                }
                catch (AppException e)
                {
                    e.Extensions["readingIndex"] = i; // nothing is saved: the transaction is rolled back
                    throw;
                }
            }

            var sentUntil = ToWholeSecond(request.Readings[^1].ReadingAt!.Value);
            if (current.LastReadingAt is null || sentUntil > current.LastReadingAt)
                current.LastReadingAt = sentUntil;
            newest = all[^1];
        }, ct);

        return new DeviceReadingsResult(
            device.MeterId, accepted, skipped, new DeviceLastReading(newest.ReadingKwh, newest.ReadingAt), alerts.Count);
    }

    /// <summary>
    /// Checks one reading against the saved ones (FR-10) and puts it at its place in <paramref name="all"/>.
    /// Returns null for an exact repeat (same time and kWh), so a request sent twice is safe.
    /// </summary>
    private Reading? Receive(long meterId, DeviceReadingItem item, List<Reading> all)
    {
        var reading = new Reading
        {
            MeterId = meterId,
            ReadingKwh = Math.Round(item.ReadingKwh!.Value, 3, MidpointRounding.AwayFromZero),
            ReadingAt = ToWholeSecond(item.ReadingAt!.Value),
            Source = ReadingSources.Simulated,
            IsReplacement = item.IsReplacement,
        };
        if (all.Any(r => r.ReadingAt == reading.ReadingAt && r.ReadingKwh == reading.ReadingKwh))
            return null;

        EnsureAcceptableTime(reading.ReadingAt);
        EnsureFits(reading, all.LastOrDefault(r => r.ReadingAt < reading.ReadingAt), all);

        // Keep the list sorted by time: the next reading of the request is checked against it.
        var next = all.FindIndex(r => r.ReadingAt > reading.ReadingAt);
        all.Insert(next < 0 ? all.Count : next, reading);
        return reading;
    }

    private static UnauthorizedException InvalidDeviceKey() =>
        new("The device key is missing, wrong or no longer valid. Stop sending and create a new key in the app.",
            ErrorCodes.InvalidDeviceKey);
}
