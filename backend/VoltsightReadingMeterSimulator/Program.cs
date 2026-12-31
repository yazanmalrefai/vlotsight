using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;
using VoltSight.MeterSimulator.Options;
using VoltSight.MeterSimulator.Services;

// The VoltSight meter simulator: plays all registered meters and sends their readings to the API (contract Section 13A).
var command = SimulatorCommand.Parse(args);
if (command is null)
{
    Console.Error.WriteLine(SimulatorCommand.Usage);
    return 1;
}

// The settings file is next to the program, wherever it is started from.
var builder = Host.CreateApplicationBuilder(new HostApplicationBuilderSettings
{
    Args = command.SettingArgs,
    ContentRootPath = AppContext.BaseDirectory,
});
builder.Logging.AddSimpleConsole(o =>
{
    o.SingleLine = true;
    o.TimestampFormat = "HH:mm:ss ";
});

builder.Services.AddOptions<SimulatorOptions>()
    .Bind(builder.Configuration.GetSection(SimulatorOptions.Section))
    .ValidateDataAnnotations()
    .ValidateOnStart();
builder.Services.AddSingleton<IClock, SystemClock>();
builder.Services.AddSingleton<IUsageModel, HouseholdUsageModel>();
builder.Services.AddHttpClient<IVoltSightApi, VoltSightApi>((services, http) =>
{
    http.BaseAddress = new Uri(services.GetRequiredService<IOptions<SimulatorOptions>>().Value.ServerUrl.TrimEnd('/') + "/");
    http.Timeout = TimeSpan.FromSeconds(30);
});
builder.Services.AddTransient<IMeterSimulator, MeterSimulator>();
if (command.Name == SimulatorCommand.Run)
{
    builder.Services.AddHostedService<SimulatorWorker>();
    builder.Services.AddHostedService<ParentProcessWatcher>();
}

using var host = builder.Build();
try
{
    _ = host.Services.GetRequiredService<IOptions<SimulatorOptions>>().Value; // checks the settings
    if (command.Name == SimulatorCommand.Run)
    {
        await host.RunAsync();
        return 0;
    }

    // One-time commands: no waiting, just one round.
    var simulator = host.Services.GetRequiredService<IMeterSimulator>();
    var done = command.Name == SimulatorCommand.Now
        ? await simulator.RunOnceAsync()
        : await simulator.ReplaceAsync(command.MeterId!.Value, command.NewKwh!.Value);
    return done ? 0 : 2;
}
catch (OptionsValidationException e)
{
    Console.Error.WriteLine("The settings are not valid:");
    foreach (var failure in e.Failures)
        Console.Error.WriteLine("  - " + failure);
    return 1;
}
