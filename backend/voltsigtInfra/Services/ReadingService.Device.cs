using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.DeviceReadings;
using VoltSight.Core.Entities;
using VoltSight.Core.Exceptions;

namespace VoltSight.Infrastructure.Services;

/// <summary>FR-09 and FR-10: the readings sent by the meter simulator.</summary>
public partial class ReadingService
{
    public async Task<IReadOnlyList<DeviceMeterResponse>> ListDeviceMetersAsync(CancellationToken ct = default)
    {
        var ids = (await meterRepository.ListAllAsync(ct)).Select(m => m.MeterId).Order().ToList();
        var latest = await Repository.GetLatestByMetersAsync(ids, ct);
        return ids
            .Select(id => new DeviceMeterResponse(
                id, latest.GetValueOrDefault(id) is { } last ? new DeviceLastReading(last.ReadingKwh, last.ReadingAt) : null))
            .ToList();
    }

    public async Task<DeviceReadingsResult> AddFromDeviceAsync(long meterId, DeviceReadingsRequest request, CancellationToken ct = default)
    {
        var userId = await OwnerOfAsync(meterId, ct);

        int accepted = 0, skipped = 0;
        Reading newest = null!;
        var (_, alerts) = await ChangeReadingsAsync(userId, meterId, async all =>
        {
            for (var i = 0; i < request.Readings!.Count; i++)
            {
                try
                {
                    var reading = Receive(meterId, request.Readings[i], all);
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
            newest = all[^1];
        }, ct);

        return new DeviceReadingsResult(
            meterId, accepted, skipped, new DeviceLastReading(newest.ReadingKwh, newest.ReadingAt), alerts.Count);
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

}
