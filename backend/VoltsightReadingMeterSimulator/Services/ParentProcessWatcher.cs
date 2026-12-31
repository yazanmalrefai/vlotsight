using System.Diagnostics;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>
/// When the API started the simulator, the simulator stops with it, also when the API was closed by force.
/// Otherwise it would stay behind and there would be two simulators after the next start.
/// </summary>
public class ParentProcessWatcher(
    IOptions<SimulatorOptions> options,
    IHostApplicationLifetime lifetime,
    ILogger<ParentProcessWatcher> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (options.Value.ParentProcessId is not { } id)
            return;

        try
        {
            using var parent = Process.GetProcessById(id);
            await parent.WaitForExitAsync(stoppingToken);
        }
        catch (ArgumentException)
        {
            // It has already stopped.
        }
        catch (OperationCanceledException)
        {
            return;
        }

        logger.LogInformation("The API has stopped, so the simulator stops too.");
        lifetime.StopApplication();
    }
}
