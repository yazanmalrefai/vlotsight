namespace VoltSight.Core.Exceptions;

/// <summary>Wrong credentials or an invalid token. Maps to HTTP 401.</summary>
public class UnauthorizedException(string message, string? code = null) : AppException(message, code);
