using VoltSight.Core.Constants;

namespace VoltSight.Core.Exceptions;

/// <summary>Maps to HTTP 404.</summary>
public class NotFoundException(string message, string code = ErrorCodes.NotFound) : AppException(message, code);
