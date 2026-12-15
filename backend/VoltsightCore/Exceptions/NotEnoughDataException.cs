namespace VoltSight.Core.Exceptions;

/// <summary>The request is correct, but there are not enough readings to answer it → 422.</summary>
public class NotEnoughDataException(string message, string? code = null) : AppException(message, code);
