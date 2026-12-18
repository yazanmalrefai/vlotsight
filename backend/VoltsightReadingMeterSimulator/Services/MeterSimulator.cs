using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;
using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>Plays one meter like a smart meter: it reads its number at fixed times, remembers it, and sends it.</summary>
public class MeterSimulator(
    IUsageModel usage,
    IStateStore store,
    IReadingSender sender,
    IClock clock,
    IOptions<SimulatorOptions> options,
    ILogger<MeterSimulator> logger) : IMeterSimulator
{
    /// <summary>The most readings the API takes in one request.</summary>
    private const int MaxPerRequest = 500;

    private SimulatorOptions Options => options.Value;

    public async Task<bool> RunOnceAsync(MeterOptions meter, bool readNow, CancellationToken ct = default)
    {
        var state = store.Get(meter.Name);
        MakeDueReadings(meter, state, clock.UtcNow, readNow);
        await store.SaveAsync(ct); // remembered before sending, so nothing is lost if the program stops now
        return await SendPendingAsync(meter, state, ct);
    }

    public async Task<bool> ReplaceAsync(MeterOptions meter, decimal newKwh, CancellationToken ct = default)
    {
        var state = store.Get(meter.Name);
        var now = clock.UtcNow;
        MakeDueReadings(meter, state, now, readNow: false); // the old meter's last readings first

        // Two readings cannot have the same time; one second later is still allowed (the server accepts 5 minutes ahead).
        var at = state.LastReadingAt >= now ? state.LastReadingAt.Value.AddSeconds(1) : now;
        Add(state, new PendingReading(Round(newKwh), at, IsReplacement: true));
        await store.SaveAsync(ct);
        logger.LogInformation("{Meter}: meter replaced, the new meter starts at {Kwh:0.000} kWh.", meter.Name, Round(newKwh));
        return await SendPendingAsync(meter, state, ct);
    }

    /// <summary>Adds a reading for every fixed time since the last reading, using the home's use in between.</summary>
    private void MakeDueReadings(MeterOptions meter, MeterState state, DateTimeOffset now, bool readNow)
    {
        if (state.LastReadingAt is null)
        {
            // The first reading: the number the user copied from the app.
            Add(state, new PendingReading(Round(meter.StartKwh), now));
            return;
        }

        var next = ReadingSchedule.Next(state.LastReadingAt.Value, Options.IntervalMinutes);

        // Off for a long time: only the last hours get their own reading; the use before them comes in the first one.
        var earliest = now.AddHours(-Options.MaxCatchUpHours);
        if (next < earliest)
            next = ReadingSchedule.Next(earliest, Options.IntervalMinutes);

        for (; next <= now; next = next.AddMinutes(Options.IntervalMinutes))
            AddUse(meter, state, next);

        if (readNow && state.LastReadingAt < now)
            AddUse(meter, state, now);
    }

    private void AddUse(MeterOptions meter, MeterState state, DateTimeOffset at) =>
        Add(state, new PendingReading(state.LastKwh!.Value + usage.KwhBetween(meter.Profile, state.LastReadingAt!.Value, at), at));

    private static void Add(MeterState state, PendingReading reading)
    {
        state.Pending.Add(reading);
        state.LastKwh = reading.ReadingKwh;
        state.LastReadingAt = reading.ReadingAt;
    }

    /// <summary>Sends the unsent readings, at most 500 a request. Returns false when the meter must stop.</summary>
    private async Task<bool> SendPendingAsync(MeterOptions meter, MeterState state, CancellationToken ct)
    {
        while (state.Pending.Count > 0)
        {
            var batch = state.Pending.Take(MaxPerRequest).ToList();
            switch (await sender.SendAsync(meter.DeviceKey, batch, ct))
            {
                case SendResult.Saved saved:
                    state.Pending.RemoveRange(0, batch.Count);
                    await store.SaveAsync(ct);
                    logger.LogInformation(
                        "{Meter}: {Accepted} reading(s) saved, {Skipped} already saved. Meter at {Kwh:0.000} kWh ({Time} Jordan time). Alerts: {Alerts}.",
                        meter.Name, saved.Accepted, saved.Skipped, saved.LastKwh, JordanText(saved.LastReadingAt), saved.AlertsTriggered);
                    break;

                case SendResult.InvalidKey:
                    logger.LogError(
                        "{Meter}: the server does not accept the device key (wrong, replaced or disconnected). " +
                        "Make a new key in the app (\"Connect the simulator\"), put it in meters.json and start again. This meter stops.",
                        meter.Name);
                    return false;

                case SendResult.Refused refused:
                    var reading = refused.ReadingIndex is { } i && i < batch.Count ? batch[i] : null;
                    logger.LogError(
                        "{Meter}: the server refused {Which}: {Status} {Code} {Detail} {Advice} " +
                        "The memory of this meter is cleared; it starts again from StartKwh. This meter stops.",
                        meter.Name,
                        reading is null ? "the request" : $"the reading of {reading.ReadingKwh} kWh at {JordanText(reading.ReadingAt)}",
                        refused.Status, refused.Code, refused.Detail, Advice(refused.Code));
                    Forget(state);
                    await store.SaveAsync(ct);
                    return false;

                case SendResult.TryLater later:
                    logger.LogWarning("{Meter}: not sent ({Reason}). {Count} reading(s) are kept and sent again later.",
                        meter.Name, later.Reason, state.Pending.Count);
                    return true;
            }
        }
        return true;
    }

    private static string Advice(string? code) => code switch
    {
        "READING_DECREASED" => "Set StartKwh in meters.json to at least the last reading shown in the app.",
        "READING_IN_FUTURE" => "Check the clock of this computer.",
        "READING_DUPLICATE_TIME" or "READING_ABOVE_NEXT" =>
            "The meter already has other readings at these times (another simulator or the demo history?).",
        _ => "",
    };

    private static void Forget(MeterState state)
    {
        state.Pending.Clear();
        state.LastKwh = null;
        state.LastReadingAt = null;
    }

    private string JordanText(DateTimeOffset time) => clock.ToJordan(time).ToString("yyyy-MM-dd HH:mm");

    private static decimal Round(decimal kwh) => Math.Round(kwh, 3, MidpointRounding.AwayFromZero);
}
