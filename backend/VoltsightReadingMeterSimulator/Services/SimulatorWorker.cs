using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>The normal mode: every interval, each meter makes and sends its readings, until Ctrl+C.</summary>
public class SimulatorWorker(
    IMeterSimulator simulator,
    IStateStore store,
    IClock clock,
    IOptions<SimulatorOptions> options,
    IHostApplicationLifetime lifetime,
    ILogger<SimulatorWorker> logger) : BackgroundService
{
    /// <summary>When a reading could not be sent, it is tried again after this time, not only at the next reading.</summary>
    private static readonly TimeSpan RetryAfter = TimeSpan.FromMinutes(1);

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var settings = options.Value;
        var active = settings.Meters.ToList();
        logger.LogInformation("Meter simulator: {Count} meter(s), a reading every {Minutes} minute(s), server {Server}. Memory: {File}. Ctrl+C stops.",
            active.Count, settings.IntervalMinutes, settings.ServerUrl, store.Location);

        while (!stoppingToken.IsCancellationRequested)
        {
            foreach (var meter in active.ToList())
                if (!await simulator.RunOnceAsync(meter, readNow: false, stoppingToken))
                    active.Remove(meter);

            if (active.Count == 0)
            {
                logger.LogError("No meter can send any more. The simulator stops.");
                lifetime.StopApplication();
                return;
            }

            var now = clock.UtcNow;
            var next = ReadingSchedule.Next(now, settings.IntervalMinutes);
            if (active.Any(m => store.Get(m.Name).Pending.Count > 0) && now + RetryAfter < next)
                next = now + RetryAfter;
            logger.LogInformation("Next at {Time} Jordan time.", clock.ToJordan(next).ToString("HH:mm:ss"));

            try
            {
                await Task.Delay(next - now, stoppingToken);
            }
            catch (OperationCanceledException)
            {
                return;
            }
        }
    }
}
