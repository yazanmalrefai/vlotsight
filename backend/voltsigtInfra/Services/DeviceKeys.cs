using System.Security.Cryptography;
using System.Text;

namespace VoltSight.Infrastructure.Services;

/// <summary>
/// FR-09: the secret keys of the meter simulator. A key looks like "vsdk_12_9fK2mQ8sLw0aZt4nV1yR7Qx2":
/// the meter id helps a person see which meter it is for; the 32 random characters make it impossible to guess.
/// </summary>
public static class DeviceKeys
{
    private const string Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    private const int SecretLength = 32;
    public const int HintLength = 4;

    /// <summary>A new key for the meter, with its hash and its last 4 characters.</summary>
    public static (string Key, string Hash, string Hint) Create(long meterId)
    {
        var key = $"vsdk_{meterId}_{RandomNumberGenerator.GetString(Alphabet, SecretLength)}";
        return (key, Hash(key), key[^HintLength..]);
    }

    /// <summary>SHA-256 in 64 lower-case hex characters. Enough for a random key; a password would need BCrypt.</summary>
    public static string Hash(string key) => Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(key)));
}
