namespace VoltSight.Core.Services;

/// <summary>Remembers logged-out tokens (by their id) until they would have expired anyway.</summary>
public interface IRevokedTokenStore
{
    void Revoke(string tokenId, DateTimeOffset expiresAt);
    bool IsRevoked(string tokenId);
}
