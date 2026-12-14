using VoltSight.Core.Services;

namespace VoltSight.Infrastructure.Services;

/// <summary>NFR-03: BCrypt hashing with a random salt per password.</summary>
public class BcryptPasswordHasher : IPasswordHasher
{
    /// <summary>2^12 rounds: about 0.25 s per hash, slow enough to resist guessing.</summary>
    private const int WorkFactor = 12;

    public string Hash(string password) => BCrypt.Net.BCrypt.HashPassword(password, WorkFactor);

    public bool Verify(string password, string passwordHash)
    {
        try
        {
            return BCrypt.Net.BCrypt.Verify(password, passwordHash);
        }
        catch (BCrypt.Net.SaltParseException)
        {
            // A stored value that is not a BCrypt hash can never match.
            return false;
        }
    }
}
