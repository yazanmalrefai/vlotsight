using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;
using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>
/// Plays every registered meter. The server's newest reading is the memory of a meter: each new reading is that number
/// plus the home's use since then. So after being off, or after an error, the next reading contains all the use.
/// </summary>
public class MeterSimulator(
    IUsageModel usage,
    IVoltSightApi api,
    IClock clock,
    IOptions<SimulatorOptions> options,
    ILogger<MeterSimulator> logger) : IMeterSimulator
{
    /// <summary>
    /// The part of each meter's use that is smaller than 0.001 kWh. In 30 seconds a home uses only a few thousandths,
    /// so without it the rounding would change the monthly total a lot.
    /// </summary>
    private readonly Dictionary<long, decimal> remainders = [];

    private int? lastCount;

    public async Task<bool> RunOnceAsync(CancellationToken ct = default)
    {
        var meters = await api.ListMetersAsync(ct);
        if (meters is null)
            return false;

        if (meters.Count != lastCount)
            logger.LogInformation("{Count} registered meter(s).", meters.Count);
        lastCount = meters.Count;

        var allSent = true;
        foreach (var meter in meters)
            allSent &= await SendNextAsync(meter, ct);
        return allSent;
    }

    public async Task<bool> ReplaceAsync(long meterId, decimal newKwh, CancellationToken ct = default)
    {
        var kwh = Round(newKwh);
        var result = await api.SendAsync(meterId, new NewReading(kwh, clock.UtcNow, IsReplacement: true), ct);
        if (result is SendResult.Failed failed)
        {
            logger.LogError("Meter {MeterId}: not replaced ({Reason}).", meterId, failed.Reason);
            return false;
        }
        logger.LogInformation("Meter {MeterId}: replaced, the new meter starts at {Kwh:0.000} kWh.", meterId, kwh);
        return true;
    }

    private async Task<bool> SendNextAsync(RegisteredMeter meter, CancellationToken ct)
    {
        var now = clock.UtcNow;
        decimal exact;
        if (meter.LastReading is not { } last)
            exact = Random.Shared.Next(10_000, 20_000); // a new meter in the app is an old meter on the wall
        else if (last.ReadingAt >= now)
            return true; // this moment already has a reading
        else
            exact = last.ReadingKwh + remainders.GetValueOrDefault(meter.MeterId)
                    + usage.KwhBetween(options.Value.Profile, last.ReadingAt, now);

        var kwh = Round(exact);
        switch (await api.SendAsync(meter.MeterId, new NewReading(kwh, now), ct))
        {
            case SendResult.Saved saved:
                remainders[meter.MeterId] = exact - kwh;
                logger.LogInformation("Meter {MeterId}: {Kwh:0.000} kWh. Alerts: {Alerts}.", meter.MeterId, kwh, saved.AlertsTriggered);
                return true;
            case SendResult.Failed failed:
                logger.LogWarning("Meter {MeterId}: not sent ({Reason}). The next reading will contain this use.", meter.MeterId, failed.Reason);
                return false;
            default:
                return false;
        }
    }

    /// <summary>Down, so the number sent is never more than the real use.</summary>
    private static decimal Round(decimal kwh) => Math.Round(kwh, 3, MidpointRounding.ToZero);
}
