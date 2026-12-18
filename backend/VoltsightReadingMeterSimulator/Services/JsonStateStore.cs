using System.Text.Json;
using VoltSight.MeterSimulator.Interfaces;
using VoltSight.MeterSimulator.Models;
using VoltSight.MeterSimulator.Options;
using Microsoft.Extensions.Options;

namespace VoltSight.MeterSimulator.Services;

/// <summary>
/// Keeps the memory of the meters in one JSON file. It is outside the program folder by default,
/// so a rebuild or "dotnet clean" does not make the meters forget their numbers.
/// </summary>
public class JsonStateStore : IStateStore
{
    private static readonly JsonSerializerOptions Json = new() { WriteIndented = true };
    private readonly Dictionary<string, MeterState> meters;

    public JsonStateStore(IOptions<SimulatorOptions> options)
    {
        Location = string.IsNullOrWhiteSpace(options.Value.StateFile)
            ? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "VoltSightMeterSimulator", "state.json")
            : Path.GetFullPath(options.Value.StateFile);

        var saved = File.Exists(Location)
            ? JsonSerializer.Deserialize<Dictionary<string, MeterState>>(File.ReadAllText(Location), Json)
            : null;
        meters = new Dictionary<string, MeterState>(saved ?? [], StringComparer.OrdinalIgnoreCase);
    }

    public string Location { get; }

    public MeterState Get(string meterName)
    {
        if (!meters.TryGetValue(meterName, out var state))
            meters[meterName] = state = new MeterState();
        return state;
    }

    public async Task SaveAsync(CancellationToken ct = default)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(Location)!);

        // Write a new file first and then replace the old one, so a crash cannot leave half a file.
        var temporary = Location + ".tmp";
        await File.WriteAllTextAsync(temporary, JsonSerializer.Serialize(meters, Json), ct);
        File.Move(temporary, Location, overwrite: true);
    }
}
