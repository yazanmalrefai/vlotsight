namespace VoltSight.Core.Exceptions;

/// <summary>
/// Base of every expected error. <see cref="Code"/> is a stable text the app can check
/// (see Constants/ErrorCodes), while the message can be reworded at any time.
/// </summary>
public abstract class AppException(string message, string? code) : Exception(message)
{
    public string? Code { get; } = code;
}
