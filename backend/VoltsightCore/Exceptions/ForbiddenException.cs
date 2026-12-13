namespace VoltSight.Core.Exceptions;

/// <summary>The user may not access this resource. Maps to HTTP 403.</summary>
public class ForbiddenException(string message) : Exception(message);
