using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>The normal mode: every interval, a reading for every registered meter, until Ctrl+C.</summary>
public class SimulatorWorker(
    IMeterSimulator simulator,
    IOptions<SimulatorOptions> options,
    ILogger<SimulatorWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var settings = options.Value;
        logger.LogInformation("Meter simulator: a reading every {Seconds} seconds for every registered meter, server {Server}.",
            settings.IntervalSeconds, settings.ServerUrl);

        try
        {
            while (true)
            {
                await simulator.RunOnceAsync(stoppingToken);

                // A meter registered in the meantime is in the next list, so it needs no restart.
                var now = DateTimeOffset.UtcNow;
                await Task.Delay(ReadingSchedule.Next(now, settings.IntervalSeconds) - now, stoppingToken);
            }
        }
        catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
        {
            // Ctrl+C, or the API has stopped.
        }
    }
}
