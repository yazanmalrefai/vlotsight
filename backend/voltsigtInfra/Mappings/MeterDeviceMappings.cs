using VoltSight.Core.Constants;
using VoltSight.Core.DTOs.MeterDevices;
using VoltSight.Core.Entities;

namespace VoltSight.Infrastructure.Mappings;

/// <summary>Turns the simulator connection of a meter into its status.</summary>
public static class MeterDeviceMappings
{
    /// <summary>FR-09: NOT_CONNECTED, WAITING, ONLINE or OFFLINE at the moment <paramref name="now"/>.</summary>
    public static string StatusAt(this MeterDevice? device, DateTimeOffset now) => device switch
    {
        null => MeterDeviceStatuses.NotConnected,
        { LastReadingAt: null } => MeterDeviceStatuses.Waiting,
        { LastReadingAt: { } last } when now - last <= MeterDeviceStatuses.OnlineWindow => MeterDeviceStatuses.Online,
        _ => MeterDeviceStatuses.Offline,
    };

    public static MeterDeviceStatusResponse ToStatusResponse(this MeterDevice? device, DateTimeOffset now) =>
        new(device.StatusAt(now), device?.KeyCreatedAt, device?.KeyHint, device?.LastReadingAt);
}
