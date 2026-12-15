namespace VoltSight.Core.Exceptions;

/// <summary>A request that breaks a business rule. Maps to HTTP 400.</summary>
public class BusinessRuleException(string message, string? code = null) : AppException(message, code);
