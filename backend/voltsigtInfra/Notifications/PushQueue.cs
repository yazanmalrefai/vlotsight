using System.Threading.Channels;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Notifications;

/// <summary>
/// A queue in memory, registered as a singleton.
/// Limitation: what is still waiting is not pushed when the API restarts, but it stays in the app's list.
/// </summary>
public class PushQueue : IPushQueue
{
    private readonly Channel<long> _waiting = Channel.CreateUnbounded<long>();

    public void Enqueue(long notificationId) => _waiting.Writer.TryWrite(notificationId);

    public IAsyncEnumerable<long> ReadAllAsync(CancellationToken ct = default) => _waiting.Reader.ReadAllAsync(ct);
}
