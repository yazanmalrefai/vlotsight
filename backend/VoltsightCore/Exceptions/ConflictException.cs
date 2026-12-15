namespace VoltSight.Core.Exceptions;

/// <summary>A request that conflicts with existing data (e.g. duplicate email). Maps to HTTP 409.</summary>
public class ConflictException(string message, string? code = null) : AppException(message, code);
