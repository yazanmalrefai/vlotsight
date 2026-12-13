namespace VoltSight.Core.Services;

/// <summary>NFR-03: one-way password hashing. Plain passwords are never stored.</summary>
public interface IPasswordHasher
{
    string Hash(string password);
    bool Verify(string password, string passwordHash);
}
