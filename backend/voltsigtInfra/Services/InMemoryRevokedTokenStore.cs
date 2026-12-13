using System.Collections.Concurrent;
using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// Logged-out token ids, kept in memory until their expiry. Registered as a singleton.
/// Limitation: the list is lost when the API restarts (tokens then stay valid until they expire).
/// </summary>
public class InMemoryRevokedTokenStore(TimeProvider clock) : IRevokedTokenStore
{
    private readonly ConcurrentDictionary<string, DateTimeOffset> _revoked = new();

    public void Revoke(string tokenId, DateTimeOffset expiresAt)
    {
        _revoked[tokenId] = expiresAt;
        RemoveExpired();
    }

    public bool IsRevoked(string tokenId) =>
        _revoked.TryGetValue(tokenId, out var expiresAt) && expiresAt > clock.GetUtcNow();

    private void RemoveExpired()
    {
        var now = clock.GetUtcNow();
        foreach (var (id, expiresAt) in _revoked)
        {
            if (expiresAt <= now)
                _revoked.TryRemove(id, out _);
        }
    }
}
