namespace VoltSight.Core.Exceptions;

/// <summary>Wrong credentials or an invalid token. Maps to HTTP 401.</summary>
public class UnauthorizedException(string message) : Exception(message);
