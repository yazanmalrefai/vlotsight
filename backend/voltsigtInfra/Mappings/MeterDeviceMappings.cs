using VoltSight.Core.Constants;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Turns the newest reading of a meter into the status of its simulator.</summary>
public static class MeterDeviceMappings
{
    /// <summary>FR-09: WAITING, ONLINE or OFFLINE at the moment <paramref name="now"/>.</summary>
    public static string DeviceStatusAt(this Reading? lastReading, DateTimeOffset now) => lastReading switch
    {
        null => MeterDeviceStatuses.Waiting,
        _ when now - lastReading.ReadingAt <= MeterDeviceStatuses.OnlineWindow => MeterDeviceStatuses.Online,
        _ => MeterDeviceStatuses.Offline,
    };
}
