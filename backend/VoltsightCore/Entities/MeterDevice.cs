namespace VoltSight.Core.Entities;

/// <summary>
/// FR-09: the connection between a meter and the meter simulator. KeyHash is the SHA-256 of the device key;
/// the key itself is never stored. LastReadingAt is the newest reading the simulator sent.
/// </summary>
public class MeterDevice
{
    public long MeterId { get; set; }
    public string KeyHash { get; set; } = null!;
    public string KeyHint { get; set; } = null!;
    public DateTimeOffset KeyCreatedAt { get; set; }
    public DateTimeOffset? LastReadingAt { get; set; }

    public Meter Meter { get; set; } = null!;
}
