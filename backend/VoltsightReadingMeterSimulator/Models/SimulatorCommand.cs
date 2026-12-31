using System.Globalization;

namespace VoltSight.MeterSimulator.Models;

/// <summary>
/// What the user asked for on the command line. Words come first; settings after them, in the form
/// --Simulator:IntervalSeconds=60, override appsettings.json.
/// </summary>
public record SimulatorCommand(string Name, long? MeterId, decimal? NewKwh, string[] SettingArgs)
{
    public const string Run = "run";
    public const string Now = "now";
    public const string Replace = "replace";

    public const string Usage = """
        Usage:
          dotnet run                             send a reading for every registered meter every 30 seconds, until Ctrl+C
          dotnet run -- now                      send one reading for every registered meter now, then stop
          dotnet run -- replace <meterId> <kWh>  the meter was replaced: the new one starts at <kWh> (FR-10)
        Settings can follow, e.g.: dotnet run -- --Simulator:IntervalSeconds=60
        """;

    /// <summary>Null when the words are not understood.</summary>
    public static SimulatorCommand? Parse(string[] args)
    {
        var words = args.TakeWhile(a => !a.StartsWith('-')).ToArray();
        var settings = args.Skip(words.Length).ToArray();
        return words switch
        {
            [] => new(Run, null, null, settings),
            [Now] => new(Now, null, null, settings),
            [Replace, var meter, var kwh] when long.TryParse(meter, CultureInfo.InvariantCulture, out var meterId)
                && decimal.TryParse(kwh, NumberStyles.Number, CultureInfo.InvariantCulture, out var value) && value >= 0
                => new(Replace, meterId, value, settings),
            _ => null,
        };
    }
}
