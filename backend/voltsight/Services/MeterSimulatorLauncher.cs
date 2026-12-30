using System.Diagnostics;
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.Hosting.Server.Features;

namespace VoltSight.Api.Services;

/// <summary>
/// Development only: starts the meter simulator when the API is ready, and stops it with the API.
/// Turn it off with the setting MeterSimulator:AutoStart=false.
/// </summary>
public sealed class MeterSimulatorLauncher(
    IServer server,
    IHostApplicationLifetime lifetime,
    IWebHostEnvironment environment,
    ILogger<MeterSimulatorLauncher> logger) : IHostedService, IDisposable
{
    private static readonly TimeSpan StopTimeout = TimeSpan.FromSeconds(3);
    private Process? _process;

    public Task StartAsync(CancellationToken cancellationToken)
    {
        // The addresses are known, and the API can receive readings, only after the start.
        lifetime.ApplicationStarted.Register(Launch);
        return Task.CompletedTask;
    }

    public async Task StopAsync(CancellationToken cancellationToken)
    {
        if (_process is null || _process.HasExited)
            return;

        try
        {
            // Ctrl+C also reaches the simulator, so first let it finish by itself.
            using var timeout = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
            timeout.CancelAfter(StopTimeout);
            await _process.WaitForExitAsync(timeout.Token);
        }
        catch (OperationCanceledException)
        {
            _process.Kill(entireProcessTree: true);
        }
    }

    public void Dispose() => _process?.Dispose();

    private void Launch()
    {
        // A problem with the simulator must never stop the API.
        try
        {
            var project = Path.GetFullPath(Path.Combine(
                environment.ContentRootPath, "..", "VoltsightReadingMeterSimulator", "VoltsightReadingMeterSimulator.csproj"));
            if (!File.Exists(project))
            {
                logger.LogWarning("The meter simulator was not started: {Project} does not exist.", project);
                return;
            }

            var serverUrl = GetServerUrl();
            if (serverUrl is null)
            {
                logger.LogWarning("The meter simulator was not started: the address of the API is not known.");
                return;
            }

            var start = new ProcessStartInfo("dotnet") { UseShellExecute = false };
            foreach (var argument in new[]
            {
                "run", "--project", project, "--",
                $"--Simulator:ServerUrl={serverUrl}",
                $"--Simulator:ParentProcessId={Environment.ProcessId}",
            })
                start.ArgumentList.Add(argument);

            _process = Process.Start(start);
            logger.LogInformation("Meter simulator started. It sends readings to {ServerUrl}.", serverUrl);
        }
        catch (Exception e)
        {
            logger.LogWarning(e, "The meter simulator could not be started.");
        }
    }

    /// <summary>The API's own address, http if there is one. "All networks" (0.0.0.0) becomes localhost.</summary>
    private string? GetServerUrl()
    {
        var addresses = server.Features.Get<IServerAddressesFeature>()?.Addresses ?? [];
        var address = addresses.FirstOrDefault(a => a.StartsWith("http://", StringComparison.OrdinalIgnoreCase))
            ?? addresses.FirstOrDefault();
        if (address is null)
            return null;

        var parsed = BindingAddress.Parse(address);
        var host = parsed.Host is "0.0.0.0" or "[::]" or "*" or "+" ? "localhost" : parsed.Host;
        return $"{parsed.Scheme}://{host}:{parsed.Port}";
    }
}
