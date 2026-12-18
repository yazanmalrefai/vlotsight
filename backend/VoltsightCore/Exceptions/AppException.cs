namespace VoltSight.Core.Exceptions;

/// <summary>
/// Base of every expected error. <see cref="Code"/> is a stable text the app can check
/// (see Constants/ErrorCodes), while the message can be reworded at any time.
/// </summary>
public abstract class AppException(string message, string? code) : Exception(message)
{
    public string? Code { get; } = code;

    /// <summary>Extra fields for the error answer, e.g. "readingIndex" for the meter simulator.</summary>
    public IDictionary<string, object?> Extensions { get; } = new Dictionary<string, object?>();
}
