namespace VoltSight.Core.Exceptions;

/// <summary>Maps to HTTP 404.</summary>
public class NotFoundException(string message) : Exception(message);
