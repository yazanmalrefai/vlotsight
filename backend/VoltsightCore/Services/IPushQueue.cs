namespace VoltSight.Core.Services;

/// <summary>
/// Notifications waiting to be pushed. They are sent in the background,
/// so saving a reading never waits for Firebase and never fails because of it.
/// </summary>
public interface IPushQueue
{
    /// <summary>Call it after the notification is committed.</summary>
    void Enqueue(long notificationId);

    /// <summary>Waits for notifications until it is cancelled.</summary>
    IAsyncEnumerable<long> ReadAllAsync(CancellationToken ct = default);
}
